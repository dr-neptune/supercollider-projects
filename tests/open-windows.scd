// Musical-contract checks for the theory/IDM revision, independent of synthesis.
(
var root=thisProcess.nowExecutingPath.dirname.dirname;
var check={ |value,message| if(value.not) { Error(message).throw } };
try {
    var score, theme, common;
    check.(File.exists(root+/+"tracks/open-windows/parts/form.scd"),"New composed form is missing");
    ~owSetupOnly=true;
    (root+/+"tracks/open-windows/score.scd").load;
    check.(~owSections.detect { |s| s.style==\bridge }.notNil,"Add the A-major contrasting passage");
    check.(~owSections.detect { |s| s.style==\bridge }.bars==16,"Move sixteen bars into the new passage");
    check.(~owSections.detect { |s| s.style==\coda }.bars==24,"Reduce the coda to twenty-four bars");
    check.(~owSections.detect { |s| s.style==\final }.start==640,"Put the final return after the new bridge");
    check.(~owHarmonyAt.(624).name=="Amaj9","Establish A major before the return");
    check.(~owHarmonyAt.(632).name=="A13","Lower G-sharp to G before D");
    check.(~owHarmonyAt.(640).name=="Dadd9","Land the final return in D major");
    check.(~owEvents.count { |e| e.role==\bassAnswer }>20,"Give the bass a recurring answer");
    check.(~owEvents.any { |e| e.role==\approach and: { e.pitch==25 } },"Use C-sharp pickups into D arrivals");
    check.(~owEvents.any { |e| e.role==\augmentation and: { e.hold>=4 } },"Develop the motif in longer values");
    check.(~owEvents.select { |e| e.role==\innerLine and: { e.beat>=64 and: { e.beat<92 } } }.collect(_.pitch)
        ==[54,53,52,54],"Give the inner pad voice its F-sharp / F / E / F-sharp line");
    check.(~owEvents.select { |e| e.role==\innerLine and: { e.beat>=624 and: { e.beat<=640 } } }.collect(_.pitch)
        ==[56,55,54],"Make the G-sharp / G / F-sharp return audible");
    check.(~owBars.copyRange(16,31).collect(_.drumRole).asSet.size==4,"Shape the break vocabulary into sixteen-bar sentences");
    check.(~owBars.size==232 and: { (~owMusicBeats-928).abs<0.0001 },"Preserve the six-minute form");
    check.((~owMakeScore.(0,232).endTime-360).abs<1,"Keep the full performance near six minutes");
    check.(~owHarmonyAt.(64).name=="Dadd9","Theme needs a clear major home");
    check.(~owHarmonyAt.(69.99).name=="Dadd9","Hold the tonic for six beats");
    check.(~owHarmonyAt.(70).name=="G6/9","Change to G inside the second bar");
    check.(~owHarmonyAt.(72).name=="Bbmaj7(#11)","Include the chromatic harmonic detour");
    check.(~owHarmonyAt.(80).name=="Bm9","Divert the dominant arrival to B minor");
    check.(~owHarmonyAt.(92).name=="D6/9","Resolve the first statement at its end");
    theme=~owEvents.select { |e| e.kind==\lead and: { e.beat>=64 and: { e.beat<72 } } };
    check.(theme.collect(_.pitch)==[66,64,69],"Establish the F#-E-A motif in its intended register");
    common=~owEvents.detect { |e| e.role==\commonTone and: { e.beat==64 } };
    check.(common.notNil and: { common.pitch==64 and: { common.hold>=12 } },"E must carry across D, G and Bb");
    ~owEvents.select { |e| e.role==\approach }.do { |pickup|
        var next=~owEvents.detect { |e| e.kind==\bass and: { e.beat>pickup.beat } };
        check.(next.notNil and: { next.pitch==26 and: { (next.beat-pickup.beat)<=0.5 } },
            "Every C-sharp pickup must resolve promptly to D on the next bass attack");
    };
    check.(~owEvents.any { |e| e.kind==\lead and: { e.beat==101.5 and: { e.pitch==71 } } },
        "Change the second statement's last question note to B");
    check.(~owEvents.any { |e| e.kind==\lead and: { e.beat==640.25 and: { e.role==\anticipation } } },
        "Anticipate the final motif by a quarter beat");
    check.(~owEvents.count { |e| e.kind==\break and: { e.role==\roll and: { e.bar>=24 and: { e.bar<28 } } } }
        >~owEvents.count { |e| e.kind==\break and: { e.role==\roll and: { e.bar>=28 and: { e.bar<32 } } } },
        "The pressure phase must be busier than the breathing phase");
    ~owEvents.do { |e|
        var bar=~owBars[e.bar], chord=~owHarmonyAt.(e.beat);
        check.(e.beat>=bar.start and: { e.beat<(bar.start+bar.beats) },"Event outside its actual bar");
        check.(e.hold>0,"Nonpositive note length");
        if([\lead,\counter,\key,\pad,\bass].includes(e.kind)) {
            check.(chord.allowed.includes(e.pitch%12) or: { e.role==\approach },"Unprepared foreground pitch at "++e.beat);
        };
    };
    ~owBars.do { |bar,index|
        check.(~owEvents.count { |e| e.bar==index and: { e.kind==\lead } }<=2,"Keep the foreground melody spacious");
    };
    check.(~owSampleFiles.size==3,"Load the two Freesound breaks and the user-linked Reese");
    check.(~owEvents.count { |e| e.kind==\break }>1000,"The recorded breaks must drive the groove");
    check.(~owEvents.any { |e| e.kind==\break and: { e[\rate]<0 } },"Include reverse pickups");
    check.(~owEvents.any { |e| e.kind==\break and: { e.hold<=0.125 } },"Include short retrigger bursts");
    ~owEvents.select { |e| e.kind==\break }.do { |e|
        check.(e[\position]>=0 and: { e[\position]<12 },"Break source position outside the fitted sample");
    };
    check.(~owCuts.size>=12,"The full form needs written ensemble cuts");
    ~owCuts.do { |cut|
        check.(cut.finish>cut.start,"Invalid cut duration");
        check.(~owEvents.select { |e| e.beat>=cut.start and: { e.beat<cut.finish } }
            .every { |e| e.role==\intrusion },"Old ensemble plays through a cut");
    };
    check.(~owCuts.any { |cut| cut.mode==\silence },"Include actual silence between blocks");
    check.(~owBars.copyRange(120,135).collect(_.mode).asSet.size>=4,"The middle needs contrasting ensemble roles");
    check.(~owEvents.select { |e| e.bar>=228 }.isEmpty,"Leave the last four bars to the release");
    score=~owMakeScore.(24,8);
    check.(score.score.count { |row| row.drop(1).any { |msg| msg[0]==\g_freeAll } }>=2,
        "The preview must clear outgoing notes and effects at both edges of its cuts");
    ["OPEN_WINDOWS_IDM_CHECKS_PASSED",~owEvents.size,~owHarmony.size,~owCuts.size].postln;
    0.exit;
} { |error| error.reportError; 1.exit };
)
