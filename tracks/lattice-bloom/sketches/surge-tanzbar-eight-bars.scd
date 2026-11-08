// KOL-31. Dedicated real-time VST capture; no main/live score changes.
// LB_SOUNDS: built lattice-bloom-sounds package; LB_TRACE: native Orca TSV.
// LB_RAW_PATH: mix L/R, lead L/R, bass L/R, marker; optional drum L/R.
// LB_SURGE_MODE=mix or palette. All ports/audio runtime belong to the caller.
// Optional mix-only selection: LB_SURGE_LEAD_PRESET and LB_SURGE_LEAD_GAIN.
(
var directory=thisProcess.nowExecutingPath.dirname;
var sounds="LB_SOUNDS".getenv,tracePath="LB_TRACE".getenv,rawPath="LB_RAW_PATH".getenv;
var mode=("LB_SURGE_MODE".getenv ? "mix").asSymbol;
var leadPreset="LB_SURGE_LEAD_PRESET".getenv ? "digital-lead";
var leadGain=("LB_SURGE_LEAD_GAIN".getenv ? "0.55").asFloat;
var bpm=("LB_SURGE_BPM".getenv ? "116").asFloat;
var beat=60/bpm,cell=8*beat,tail=6.1;
var harmonyPath="LB_SURGE_HARMONY".getenv,harmony;
var drumPath="LB_SURGE_DRUM_PLAN".getenv,drumPlan,captureChannels=7;
var server=Server(\lbSurgeAudition,NetAddr("127.0.0.1","LB_SERVER_PORT".getenv.asInteger));
var group,sourceGroup,master,disk,recordBuffer,drumBus,drumRoomBus,leadBus,bassBus,recordBus;
var buffers=List.new,plugins=List.new,leadPlugins=List.new,bassPlugin;
var active=true,stopping=false,finished=Condition(false),cleanup,run;
var events=List.new,serial=2100,allocate={serial=serial+1;serial};
var ids=(bass:1001,lead:1002,glint:1003,space:1004);
var presetNames=if(mode==\palette,["digital-lead","radon","flawed-science"],[leadPreset]);
var sampleNames=["kick_10","snare_02","snare_16","hihat_02","hihat_05","rimshot_04","clap_02","tom_04"];
var sampleChannels=[1,2,1,1,1,1,2,1];
var add={ |time,kind,data| events.add([time,kind,data]) };
var get={ |msg,key| msg[msg.indexOf(key)+1] };
var duration=if(mode==\palette,3*(cell+2),32*beat);

if([sounds,tracePath,rawPath].any(_.isNil)) {Error("LB_SOUNDS, LB_TRACE and LB_RAW_PATH are required").throw};
if([\mix,\palette].includes(mode).not) {Error("Invalid LB_SURGE_MODE").throw};
if(["digital-lead","radon","flawed-science","flawed-science-poly"].includesEqual(leadPreset).not) {Error("Invalid lead preset").throw};
(directory +/+ "dark-physical-eight-bars.scd").load;
if(harmonyPath.notNil) {
    harmonyPath.load;harmony=~lbHarmony;
    if(mode==\mix) {duration=duration+(beat*harmony.returnBeats)};
};
if(drumPath.notNil) {
    drumPath.load;drumPlan=~lbDrums;tail=drumPlan.tail;captureChannels=9;
};
server.options.numInputBusChannels=0;
server.options.numOutputBusChannels=2;
server.options.sampleRate=48000;
server.options.memSize=262144;
server.options.maxNodes=4096;
server.latency=0.15;

// The scoped server is owned by this sketch. Stop clears only its queue,
// closes DiskOut before its file, then releases nodes/buffers and the server.
cleanup={ |reason=\natural|
    if(stopping.not) {
        stopping=true;active=false;
        if(thisThread!==run) {run.stop};
        if(reason==\emergency and: {CmdPeriod.freeServers}) {disk=nil;group=nil};
        Routine({
            if(server.serverRunning) {
                server.sendMsg(\clearSched);
                plugins.do { |p| if(p.isOpen) {p.midi.allNotesOff(0)} };
                if(disk.notNil) {disk.free;server.sync};
                if(recordBuffer.notNil) {recordBuffer.close;server.sync};
                if(group.notNil) {group.free;server.sync};
                buffers.do(_.free);
                if(recordBuffer.notNil) {recordBuffer.free};
                server.sync;
                ["LB_SURGE_CLEANED",reason,Main.elapsedTime].postln;
                server.quit;
            };
            CmdPeriod.remove(~lbSurgeEmergency);
            finished.test=true;finished.signal;
            if("LB_SURGE_EXIT".getenv != "0") {if(reason==\failed,1,0).exit};
        }).play(AppClock);
    };
    finished
};
~lbSurgeStop=cleanup;
~lbSurgeEmergency={cleanup.(\emergency)};
CmdPeriod.add(~lbSurgeEmergency);
OSCdef(\lbSurgeManualStop,{cleanup.(\manual)},'/lbSurge/stop');
OSCdef(\lbSurgeEmergencyRequest,{CmdPeriod.run},'/lbSurge/emergency');
OSCdef(\lbSurgeReloadRequest,{
    var done=cleanup.(\reload);
    Routine({
        done.wait;
        thisProcess.interpreter.executeFile(directory +/+ "surge-tanzbar-eight-bars.scd");
    }).play(AppClock);
},'/lbSurge/reload');

run=Routine({
    var makePlugin,playEvent,begin,prepared,bundleOffset;
    try {
        server.bootSync;
        if(active.not) {Error("Audition cancelled during boot").throw};
        ["LB_SURGE_BOOTED",server.addr.port].postln;
        SynthDef(\lbSurgeHost, { |out=0,gain=0.22,lowpass=8000,highpass=120|
            var raw=VSTPlugin.ar(nil,2,id:\instrument);
            Out.ar(out,LPF.ar(HPF.ar(LeakDC.ar(raw),highpass),lowpass)*gain);
        }).asSynthDesc;
        [1,2].do { |channels|
            SynthDef(("lbTanz"++channels).asSymbol, { |out=0,buf=0,amp=0.3,rate=1,
                hold=0.2,pan=0,highpass=30|
                var raw=PlayBuf.ar(channels,buf,BufRateScale.kr(buf)*rate,1,0,0);
                var env=EnvGen.ar(Env.linen(0.0005,(hold-0.0065).max(0.005),0.006),doneAction:2);
                var filtered=HPF.ar(LeakDC.ar(raw),highpass);
                var stereo=if(channels==1) {Pan2.ar(filtered,pan)}
                    {Balance2.ar(filtered[0],filtered[1],pan)};
                Out.ar(out,stereo*env*amp);
            }).asSynthDesc;
        };
        SynthDef(\lbSurgeMaster, { |drums=0,lead=0,bass=0,out=0,t_mark=0,t_bar=0|
            var d=In.ar(drums,2),l=In.ar(lead,2),b=In.ar(bass,2);
            var mix=LeakDC.ar(HPF.ar(d+l+b,28));
            var limited=Limiter.ar(mix,0.92,0.01);
            var marker=Trig1.ar(K2A.ar(t_mark),SampleDur.ir)
                +(Trig1.ar(K2A.ar(t_bar),SampleDur.ir)*0.25);
            // Marker shares the mix limiter's delay for exact output alignment.
            marker=DelayN.ar(marker,0.03,0.02);
            Out.ar(out,limited++l++b++[marker]++if(drumPlan.notNil,{d},{[]}));
            Out.ar(0,limited);
        }).asSynthDesc;
        SynthDef(\lbSurgeDisk, { |in=0,buf=0| DiskOut.ar(buf,In.ar(in,captureChannels)) }).asSynthDesc;
        // Send explicitly to this dedicated server, not the default server.
        [\lbSurgeHost,\lbTanz1,\lbTanz2,\lbSurgeMaster,\lbSurgeDisk].do { |name|
            SynthDescLib.global.at(name).def.send(server);
        };
        if(drumPlan.notNil) {
            drumPlan.synthNames.do { |name| SynthDescLib.global.at(name).def.send(server) };
        };
        server.sync;
        drumBus=Bus.audio(server,2);leadBus=Bus.audio(server,2);
        bassBus=Bus.audio(server,2);recordBus=Bus.audio(server,captureChannels);
        group=Group.head(server.defaultGroup);sourceGroup=Group.head(group);
        if(drumPlan.notNil) {
            drumRoomBus=Bus.audio(server,2);
            Synth.after(sourceGroup,\lbOpenDrumRoom,[\in,drumRoomBus,\out,drumBus]);
        };
        master=Synth.tail(group,\lbSurgeMaster,[\drums,drumBus,\lead,leadBus,\bass,bassBus,\out,recordBus]);
        sampleNames.do { |name|
            buffers.add(Buffer.read(server,directory +/+ "../samples/tanzbar/wa_tanzbar_"++name++".wav"));
        };
        server.sync;
        VSTPlugin.search(server,["SWH_SURGE_VST".getenv],options:(save:false),verbose:false);
        server.sync;
        makePlugin={ |name,out,gain,highpass,lowpass|
            var node=Synth.head(sourceGroup,\lbSurgeHost,[\out,out,\gain,gain,
                \highpass,highpass,\lowpass,lowpass]);
            var controller=VSTPluginController(node,\instrument),ready=Condition(false),success=false;
            plugins.add(controller);
            ["LB_SURGE_LOADING",name].postln;
            controller.open("Surge XT.vst3",editor:false,action:{ |p,ok|
                success=ok;ready.test=true;ready.signal;
            });
            ready.wait;
            if(success.not) {Error("Cannot open Surge XT").throw};
            if(active.not) {Error("Audition cancelled while loading").throw};
            ready.test=false;success=false;
            controller.readProgram(sounds +/+ "presets" +/+ (name++".vstpreset"),action:{ |p,ok|
                success=ok;ready.test=true;ready.signal;
            });
            ready.wait;
            if(success.not) {Error("Cannot load "++name).throw};
            controller.setTempo(bpm);controller.midi.control(0,1,0);
            ["LB_SURGE_PRESET_READY",name,controller.latency].postln;
            controller
        };
        presetNames.do { |name|
            leadPlugins.add(makePlugin.(name,leadBus,if(mode==\mix,leadGain,0.22),140,8000))
        };
        if(mode==\mix) {bassPlugin=makePlugin.("dark-bass",bassBus,0.24,26,2800)};
        0.35.wait;server.sync;
        if(active.not) {Error("Audition cancelled before recording").throw};

        File.readAllString(tracePath).split(Char.nl).do { |line|
            if(line.size>0) {
                var fields=line.split(Char.tab),frame=fields[0].asInteger,path=fields[1];
                if(frame>=128 and: {frame<256}) {
                    var args=fields.copyRange(2,fields.size-1).collect(_.asInteger);
                    var messages=~lbCommands.(path,args,frame,16,1000,ids,allocate,beat);
                    var time=(frame-128)*beat/4,step=frame%16;
                    if(path=="/m") {
                        messages.do { |entry|
                            var msg=entry[1],pitch=get.(msg,\freq).cpsmidi.round.asInteger;
                            var hold=get.(msg,\hold)*0.78,velocity=(get.(msg,\velocity)*110).clip(1,120).asInteger;
                            if(mode==\mix) {
                                if(harmony.notNil) {
                                    var steps=[0,3,6,8,11,14,16,22],selected=steps.indexOf(frame%32);
                                    var notes=harmony.voicings[frame.div(32)%4][selected];
                                    var next=if(selected==7,32,steps[selected+1]);
                                    hold=hold.min((next-(frame%32))*beat/4*0.9);
                                    notes.do { |note,i|
                                        var v=if(i==3,velocity,(velocity*harmony.innerVelocity).round.asInteger);
                                        add.(time+entry[0],\on,[0,note,v]);
                                        add.(time+entry[0]+hold,\off,[0,note]);
                                    };
                                } {
                                    add.(time+entry[0],\on,[0,pitch,velocity]);
                                    add.(time+entry[0]+hold,\off,[0,pitch]);
                                };
                            } {
                                if(frame<160) {
                                    3.do { |i|
                                        var shift=i*(cell+2);
                                        add.(time+entry[0]+shift,\on,[i,pitch,velocity]);
                                        add.(time+entry[0]+shift+hold,\off,[i,pitch]);
                                    };
                                };
                            };
                        };
                    };
                    if(mode==\mix) {
                        switch(path.asSymbol,
                            '/t', {if(step==0) {add.(time,\barMarker,[])}},
                            '/b', {messages.do { |entry|
                                var msg=entry[1],pitch=get.(msg,\freq).cpsmidi.round.asInteger;
                                var hold=get.(msg,\decay)-0.08;
                                if(harmony.notNil) {
                                    // Stable root pedals keep the upper-structure
                                    // harmony clear instead of reharmonizing it
                                    // accidentally with the old bass intervals.
                                    pitch=harmony.bassRoots[frame.div(32)%4];
                                };
                                add.(time+entry[0],\bassOn,[pitch,if(step==0,88,78)]);
                                add.(time+entry[0]+hold,\bassOff,[pitch]);
                            }},
                            '/k', {messages.do { |entry|
                                add.(time+entry[0],\drum,[0,if(step==0,0.56,0.46),0.30,1,0,28]);
                            }},
                            '/s', {messages.do { |entry|
                                add.(time+entry[0],\drum,[1,if(step==12,0.50,0.43),0.24,0.97,-0.06,100]);
                            }},
                            '/h', {messages.do { |entry|
                                var open=args[0]==4;
                                add.(time+entry[0],\drum,[if(open,4,3),if(open,0.14,0.11),
                                    if(open,0.19,0.065),1+(args[0]*0.009),if(args[0].even,0.24,-0.23),2600]);
                            }},
                            '/x', {messages.do { |entry|
                                add.(time+entry[0],\drum,[if(args[0].even,5,2),0.12,0.065,
                                    [1,0.91,1.08].wrapAt(args[0]),args[0].linlin(0,4,-0.35,0.35),550]);
                            }}
                        );
                    };
                };
            };
        };
        if(harmony.notNil and: {mode==\mix}) {
            // Let the listener hear the A-altered -> D-minor return rather
            // than ending the preview on an unresolved dominant.
            harmony.voicings[0][0].do { |note,i|
                add.(32*beat,\on,[0,note,if(i==3,79,57)]);
                add.(32*beat+(beat*0.7),\off,[0,note]);
            };
            add.(32*beat,\bassOn,[harmony.bassRoots[0],88]);
            add.(32*beat+(beat*0.7),\bassOff,[harmony.bassRoots[0]]);
            add.(32*beat,\drum,[0,0.56,0.30,1,0,28]);
        };
        if(drumPlan.notNil and: {mode==\mix}) {
            events=events.reject { |entry| entry[1]==\drum };
            drumPlan.hits.do { |hit| add.(hit[0]*beat/4,\drum,hit.copyRange(1,hit.size-1)) };
        };
        add.(0,\marker,[]);
        events=events.sort { |a,b| a[0]<b[0] };
        recordBuffer=Buffer.alloc(server,65536,captureChannels);server.sync;
        recordBuffer.write(rawPath,"wav","float",0,0,true);server.sync;
        disk=Synth.tail(group,\lbSurgeDisk,[\in,recordBus,\buf,recordBuffer]);server.sync;
        ["LB_SURGE_RECORD_READY",mode,events.size,Main.elapsedTime].postln;
        0.3.wait;
        playEvent={ |entry|
            var data=entry[2];
            server.makeBundle(false,{
                switch(entry[1],
                    \marker,{master.set(\t_mark,1)},
                    \barMarker,{master.set(\t_bar,1)},
                    \on,{leadPlugins[data[0]].midi.noteOff(0,data[1],0);
                        leadPlugins[data[0]].midi.noteOn(0,data[1],data[2])},
                    \off,{leadPlugins[data[0]].midi.noteOff(0,data[1],0)},
                    \bassOn,{bassPlugin.midi.noteOn(0,data[0],data[1])},
                    \bassOff,{bassPlugin.midi.noteOff(0,data[0],0)},
                    \drum,{
                        if(drumPlan.notNil) {
                            var name=("lbOpenTanz"++sampleChannels[data[0]]).asSymbol;
                            var controls=[\out,drumBus,\room,drumRoomBus,\buf,buffers[data[0]],
                                \amp,data[1],\hold,data[2],\rate,data[3],\pan,data[4],
                                \highpass,data[5],\send,data[6],\drive,data[7]];
                            if(data[0]==0 and: {drumPlan.kickSynth.notNil}) {
                                name=drumPlan.kickSynth;
                                controls=controls++[\noiseAmt,data[8],\pulseWidth,data[9],\seed,data[10]];
                            };
                            Synth.head(sourceGroup,name,controls);
                        } {
                            Synth.head(sourceGroup,("lbTanz"++sampleChannels[data[0]]).asSymbol,
                                [\out,drumBus,\buf,buffers[data[0]],\amp,data[1],\hold,data[2],
                                    \rate,data[3],\pan,data[4],\highpass,data[5]]);
                        }
                    }
                );
            })
        };
        // Build cold MIDI/Synth message paths before choosing the start time.
        // Larger chord scores must not consume their own scheduling margin.
        prepared=events.collect { |entry| [entry,playEvent.(entry)] };
        begin=Main.elapsedTime+0.8;
        // sendBundle offsets are relative to this thread's frozen logical
        // time, not the physical clock advancing while we serialize packets.
        bundleOffset=begin-thisThread.seconds;
        ["LB_SURGE_PLAY_START",mode,begin,duration].postln;
        prepared.do { |item|
            var entry=item[0],bundle=item[1],remaining=begin+entry[0]-Main.elapsedTime;
            if(remaining<=0) {Error("Missed preview scheduling deadline").throw};
            server.sendBundle(bundleOffset+entry[0],*bundle);
            (["LB_SURGE_EVENT",entry[0],entry[1]]++entry[2]++[remaining]).postln;
        };
        (begin+duration+tail+server.latency-thisThread.seconds).max(0).wait;
        plugins.do { |p| p.midi.allNotesOff(0) };
        cleanup.(\natural);
    } { |error|
        error.reportError;
        cleanup.(\failed);
    };
});
~lbSurgeRun=run;
~lbSurgeFinished=finished;
run.play(AppClock);
)
