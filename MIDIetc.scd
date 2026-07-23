
~dbSpec = ControlSpec(0.ampdb, 2.ampdb, \db);

//~speedSpc = ControlSpec(5.0, 0.05, 'exp',0, 1.0);

MIDIdef.cc(\fadersInfra, {|val, cnum|
//[\cntl, cnum, val].postln;
	switch(cnum,
		0, {~setAmps[0].value(~dbSpec.map(val/127))},
		1, {~setDcy.value(~dcySpec.map(val/127))},
		2, {~setAmps[2].value(~dbSpec.map(val/127))},
		3, {~ampSines = ~dbSpec.map(val/127); z.groupS.set(\amp, ~ampSines.dbamp); },
		6, {z.clocky.tempo = ~tempoMidi.map(val/127)/60;
			{z.tempoPatts.valueAction= z.clocky.tempo*60;}.defer},
		7, {
				z.clockRing.tempo = ~tempoSpec.map(val/127)/60;
				z.groupRM.set(\speed,
					~tempoSpec.map(val/127).linlin(10,720,0.05, 2));
			},
		// 5, {z.groupE.set(\speed, ~speed = ~speedSpc.map(val/127));  },
		5, {z.clockS.tempo = ~tempoMidi.map(val/127)/60;},
		4, {~tuneVol = ~dbSpec.map(val/127);
				z.groupT.set(\amp, ~tuneVol.dbamp)},
		16, {~knobVal[0]  = ~knobSpec.map(val/127)},
		17, {~knobTime.value(~dtimeSpec.map(val/127))},
		18, {~knobSet.value(~knobSpec.map(val/127))},
		19, {~speedSet.value(~speedSpec.map(val/127))}
	);
});

MIDIdef.cc(\butts, {|val, cnum|
//	[\cntl, cnum, val].postln;
	switch(cnum,
		32, {if (val == 127) {
				{z.rmB.valueAction = z.rmB.value.switch(0,1,1,0)}.defer
			}},
		33, {if (val == 127) {
				{z.patt.valueAction = z.patt.value.switch(0,1,1,0)}.defer
			}},
		34, {if (val == 127) {
			{z.telemetry.valueAction = z.telemetry.value.switch(0,1,1,0)}.defer
			}},
		35, {if (val == 127) {
			{z.sinusB.valueAction = z.sinusB.value.switch(0,1,1,0)}.defer
			}},
		58, {if (val == 127) {
			{z.ringButtons[0].valueAction = z.ringButtons[0].value.switch(0,1,1,0)}.defer
			}},
		59, {if (val == 127) {
			{z.ringButtons[2].valueAction = z.ringButtons[2].value.switch(0,1,1,0)}.defer
			}},
		46, {if (val == 127) {
			{z.ringButtons[4].valueAction = z.ringButtons[4].value.switch(0,1,1,0)}.defer
			}},
		60, {if (val == 127) {
			{z.ringButtons[1].valueAction = z.ringButtons[1].value.switch(0,1,1,0)}.defer
			}},
		61, {if (val == 127) {
			{z.ringButtons[3].valueAction = z.ringButtons[3].value.switch(0,1,1,0)}.defer
			}},
		62, {if (val == 127) {
			{z.ringButtons[5].valueAction = z.ringButtons[5].value.switch(0,1,1,0)}.defer
			}},
		48, { if (val == 127) {
				{z.ringHi.valueAction = z.ringHi.value.switch(0,1,1,0)}.defer
			}},
		64, { if (val == 127) {
				{z.ringLo.valueAction = z.ringLo.value.switch(0,1,1,0)}.defer
			}},
		39, { if (val == 127) {
					{z.oscB.valueAction = z.oscB.value.switch(0,1,1,0)}.defer}},
		55, { if (val == 127) {
				{ z.meterB.valueAction = z.meterB.value.switch(0,1,1,0)}.defer}},
		71, { if (val == 127) {
				{ z.timerB.valueAction = z.timerB.value.switch(0,1,1,0)}.defer}},
		50, { if (val == 127) {
				~single1 = true; ~numFile = 14;
				{z.telemetry.valueAction = z.telemetry.value.switch(0,1,1,0)}.defer;
				r {0.5.wait; ~single1 = false; }.play;
			  }
			},
		37, { if (val == 127) {
			 {z.pattButts[0].valueAction = z.pattButts[0].value.switch(0,1,1,1)}.defer
		}},
		53, { if (val == 127) {
			 {z.pattButts[1].valueAction = z.pattButts[1].value.switch(0,1,1,1)}.defer
		}},
		69, { if (val == 127) {
			 {z.pattButts[2].valueAction = z.pattButts[2].value.switch(0,1,1,1)}.defer
		}},
		38, { if (val == 127) {
			 {z.pattButts[3].valueAction = z.pattButts[3].value.switch(0,1,1,1)}.defer
		}},
		54, { if (val == 127) {
			 {z.pattButts[4].valueAction = z.pattButts[4].value.switch(0,1,1,1)}.defer
		}},
		70, { if (val == 127) {
			 {z.pattButts[5].valueAction = z.pattButts[5].value.switch(0,1,1,1)}.defer
		}},
		68, { if (val == 127) {
			{z.resetPats.valueAction=  0}.defer
		}}
		);
});

MIDIdef.cc(\registro, {|val, cnum|
//	[\cntl, cnum, val].postln;
	switch(cnum,
		43, {if (val == 127) {
				{z.register[0].valueAction = z.register[0].value.switch(0,1,1,0)}.defer
			}},
		44, {if (val == 127) {
				{z.register[1].valueAction = z.register[1].value.switch(0,1,1,0)}.defer
			}},
		42, {if (val == 127) {
				{z.register[2].valueAction = z.register[2].value.switch(0,1,1,0)}.defer
			}},
		41, {if (val == 127) {
				{z.register[3].valueAction = z.register[3].value.switch(0,1,1,0)}.defer
			}},
		45, {if (val == 127) {
				{z.register[4].valueAction = z.register[4].value.switch(0,1,1,0)}.defer
			}}
		);
});