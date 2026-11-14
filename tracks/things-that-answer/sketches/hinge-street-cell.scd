// Two-bar physical event cell for the approved 16-bar hinge.
// The same rendered file is to be heard under the exchange and at its reveal.
// Export only: TTA_HINGE_CELL_SCORE_OSC=/absolute/path/cell.osc ./bin/sclang -D this-file
// TTA_HINGE_CELL_STEM=body omits object attacks and the quiet bus bed for diagnosis.
// Render stereo 48 kHz float with scsynth -z 32, then remove exactly 16800
// frames (0.35 s). The 32-frame block puts lead and compensation on its grid.
(
var directory=thisProcess.nowExecutingPath.dirname.dirname;
var output="TTA_HINGE_CELL_SCORE_OSC".getenv;
var stem="TTA_HINGE_CELL_STEM".getenv ? "cell";
var rows=List.new,serial=18000,append,allocate,files,room,beat=60/116;
var lead=0.35,duration=5.5,latency=1024/48000,phraseOnsets=[0,1,2.5,3.5,4.5,6,7];
var pitches=[60,62,64,69,71,60,64];
// The prepared key file has leading quiet: its first rattle begins at 0.689 s.
var impacts=[1,2,3,0,1,2,0],positions=[0.688,0,0.535,0,0.688,0,0];
var impactHolds=[0.20,0.17,0.20,0.16,0.18,0.17,0.20];
var impactAmps=[0.38,0.35,0.40,0.20,0.34,0.32,0.20];
var pans=[-0.22,-0.13,-0.06,0.13,0.21,-0.09,0.08];
if(output.isNil) {Error("Set TTA_HINGE_CELL_SCORE_OSC: this is an export-only preparation sketch").throw};
if(["cell","body"].includesEqual(stem).not) {Error("Choose cell or body stem").throw};
(directory+/+"parts/prepared-data.scd").load;
(directory+/+"parts/voices.scd").load;
(directory+/+"parts/glass-street-voice.scd").load;
files=["glass","keys","latch","paper","bus"].collect { |name|
    directory+/+"samples/prepared-v1"+/+(name++".wav")
};
files.do { |path| if(File.exists(path).not) {Error("Missing source: "++path).throw} };
// A short room ties the objects into one recording; the final 0.65 s decays to zero.
room=SynthDef(\ttaHingeCellRoom,{ |in=16,out=0,amp=1|
    var dry=In.ar(in,2);
    var reverberated=JPverb.ar(HPF.ar(dry,180),0.86,0.68,0.7,
        modDepth:0.035,modFreq:0.17,low:0.3,high:0.48);
    var fade=EnvGen.ar(Env([1,1,0],[lead+duration-0.04-0.65,0.65],-5),doneAction:2);
    Out.ar(out,LeakDC.ar(dry+(reverberated*0.095))*amp*fade);
});
append={ |time,msg| rows.add([time,msg]) };
allocate={serial=serial+1;serial};
[~ttaGlassDef,~ttaObjectDef,~ttaTransportDefinition,room].do { |def|
    append.(0,[\d_recv,def.asBytes])
};
files.do { |path,i| append.(0,[\b_allocRead,i,path]) };
append.(0.02,[\g_new,17000,0,0]);
append.(0.04,[\s_new,\ttaHingeCellRoom,allocate.(),1,17000,\in,16]);
phraseOnsets.do { |at,i|
    var time=lead+(at*beat),interpolation=[0.59,0.61,0.63,0.64,0.65,0.62,0.63][i];
    // Early scheduling compensates AudioTransport's 1024-frame latency.
    // Pitch ratio always comes from the measured 2008.30078125 Hz source ring.
    append.(time-latency,[\s_new,\ttaGlassStreet,allocate.(),0,17000,
        \out,16,\buf,0,\streetBuf,4,\freq,pitches[i].midicps,
        \rootHz,~ttaGlassRoot,\hold,0.24,\amp,0.78,\pan,pans[i]*0.65,
        \interpolation,interpolation,\streetPosition,0.35+(i*0.43),
        \streetGain,2.3,\anchor,0.30]);
    if(stem=="cell") {
        // These are physical impacts, never a walking pulse. Glass attacks run
        // at source speed here; their tuned body is the transport voice above.
        append.(time,[\s_new,\ttaObject,allocate.(),0,17000,
            \out,16,\buf,impacts[i],\position,positions[i],\rate,1,
            \hold,impactHolds[i],\attack,0.001,\release,0.055,
            \amp,impactAmps[i],\pan,pans[i],\hp,160,\lp,8200]);
    };
};
if(stem=="cell") {
    append.(lead,[\s_new,\ttaObject,allocate.(),0,17000,
        \out,16,\buf,4,\position,0.25,\hold,4.75,\attack,0.32,
        \release,1.15,\amp,0.035,\pan,0.20,\hp,170,\lp,3600]);
};
append.(lead+duration+0.02,[\n_free,17000]);
files.do { |path,i| append.(lead+duration+0.025,[\b_free,i]) };
append.(lead+duration+0.03,[0]);
Score.new.score_(rows.asArray).sort.write(output,TempoClock.new(1));
["TTA_HINGE_CELL_EXPORTED",stem,lead+duration+0.03,
    "TRIM_LEAD_FRAMES",16800,"KEEP_FRAMES",264000].postln;
0.exit;
)
