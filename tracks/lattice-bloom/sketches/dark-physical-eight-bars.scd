// KOL-24: eight-bar arrangement audition, source bars 9–16 at 116 BPM.
// Export through score.scd with LB_ENGINE_PATH pointing to this saved file.
// Use the adjacent Orca sketch: fixed hook, composed kick/bass rhythm.
// Reuse every SynthDef, including the FM attack and feedback configurations.
(
var directory=thisProcess.nowExecutingPath.dirname;
var original,set;
(directory +/+ "../parts/engine.scd").load;
original=~lbCommands;
set={ |message,key,value|
    var index=message.indexOf(key);
    if(index.notNil) {message[index+1]=value} {message=message++[key,value]};
    message
};
~lbCommands={ |path,args,frame,bus,group,ids,allocate,beatSeconds=0.51724138|
    var messages=original.(path,args,frame,bus,group,ids,allocate,beatSeconds);
    var phase=frame%32,step=frame%16,bar=frame.div(16);
    switch(path.asSymbol,
        '/t', {
            // A drier foreground and lower room coverage expose the pulse.
            // Omit the old phrase-end zap flurries in this first backbone test.
            messages=if(step==0) {[
                [0,[\n_set,ids.space,\beat,beatSeconds,\roomMix,0.08]],
                [0,[\n_set,ids.lead,\send,0.07]],
                [0,[\n_set,ids.glint,\send,0.18]]
            ]} {[]};
        },
        '/k', {
            messages=[[
                if(step.odd,beatSeconds*0.028,0),
                [\s_new,\swhCircuitKick,allocate.value,0,group,
                    \out,bus,\roomBus,bus+2,
                    \amp,if([0,16].includes(phase),0.88,0.74)*0.86,
                    \shade,if([0,16].includes(phase),0.97,1.02),\send,0.03]
            ]];
        },
        '/b', {
            messages=messages.collect { |entry|
                var message=entry[1].copy;
                message=set.(message,\amp,0.48);
                message=set.(message,\decay,if([0,16].includes(phase),0.34,0.26));
                message=set.(message,\velocity,if([0,16].includes(phase),1.02,0.93));
                [entry[0],message]
            };
        },
        '/c', {
            messages=if([8,12].includes(bar)) {
                [messages[0],messages[2]].collect { |entry|
                    var message=entry[1].copy;
                    message=set.(message,\amp,0.011);
                    message=set.(message,\hold,0.10);
                    [entry[0],message]
                }
            } {[]};
        }
    );
    messages
};
)
