//Pbind(\pan, -1, \out, Pseq((0..3), inf)).play
s = Server.default;
s.sendBundle(nil, [\error, 0]);



MIDIClient.init;
MIDIIn.connectAll;

// es MIDIOut(2);
m = MIDIOut(2);

z = ();
w = ();

~path = thisProcess.nowExecutingPath.dirname;


~fundamental = 36.midicps; // DO

~harmonyx = Object.readArchive(~path.drop(-5) ++ "harmonyxABC.dict");
~pitches = List.newUsing(~harmonyx[0].harm);
//~fund = 64.midicps; // E4!!!


z.groupInput = Group(s, addAction: \addToHead);
z.groupRM = Group(z.groupInput, \addAfter);
z.groupS = Group(z.groupRM, \addAfter);
z.groupE = Group(z.groupS, \addAfter);
z.groupT = Group(z.groupE, \addAfter);
z.groupScope = Group(z.groupT, \addAfter);


~numOuts = 2; // 4
~firstIn = 8; // 8
~inputBus = 70;
~firstOut = 0;
~outScope = 50;
~inGain = 2;

z.vols = []!4;

"Syns2.scd".loadRelative;
"pattsMoogSubH.scd".loadRelative;
"funcs2.scd".loadRelative;
"MIDIetc.scd".loadRelative;

~dtime = 0.6;
~dcy = 5;
~mix =0.2;
~speed = 0.05;

r {
	1.wait;
	z.mixScope = Synth(\mixScope, [\out, ~outScope], z.groupScope);

	~setMoogsVols = {
		z.moog1 = Synth(\mixMoogs, [\out, ~inputBus, \in1, ~firstIn, \in2, ~firstIn +1], z.groupInput);
//		z.moog2 = Synth(\mixMoogs, [\out, 71, \in1, ~firstIn, \in2, ~firstIn +2], z.groupInput);
		z.inputSpec = ControlSpec(0,1.0, 'lin', 0, 0.5);
		MIDIdef.cc(\moogFades, {|val, cnum|
//			[\cnum, cnum, val].postln;
			switch(cnum,
				16, {z.moog1.set(\fade, z.inputSpec.map(val/127))});
			// 21, {z.moog2.set(\fade, z.inputSpec.map(val/127))}
			// );
		});
	}.value;
}.play;



z.w = Window("nitchzoSubH",Rect(1012, 305, 550, 750));
z.w.view.background = Color(0.6, 0.55, 0.6, 0.975);
z.view = CompositeView(z.w, Rect(10, 5, 530, 150));
z.view.decorator = FlowLayout(z.view.bounds);
z.view.background = Color(0.1, 0.1, 0.0, 0.1);


z.view2 = CompositeView(z.w, Rect(10, 158, 530, 390));
z.view2.decorator = FlowLayout(z.view.bounds);
z.view2.background = Color(0.3, 0.2, 0.3, 0.5);

z.view3 = CompositeView(z.w, Rect(10, 550, 530, 195));
z.view3.decorator = FlowLayout(z.view.bounds);
z.view3.background = Color(0.25, 0.2, 0.35, 0.5);

z.font = Font("Optima", 16);
z.fonty = Font("Optima", 14);
z.fontee = Font("Optima", 12);
z.bigFont = Font("Optima", 24);
//z.view.decorator.shift(60,0);
//z.text1 = StaticText(z.view, 320@20).string_("     registro                ringM               material").font_(z.font);
//z.view.decorator.nextLine;

z.register = []!5;
z.registerState = {0}!5;
z.registerN = [\rayosX, \ultravioleta, \visible, \infrarrojo, \microondas].reverse;
z.registerN.do{|x,i|
	z.view.decorator.shift(60,0);
	z.register[i] = Button(z.view, 100@25).states_([
		[x, Color.grey(1,1), Color.blue(0.5, 0.5)],
		[x, Color.grey(1,1), Color.red(0.9, 0.8)]
	]);
	z.register[i].font_(z.font);
	z.register[i].action_({|b| z.registerState[i] = b.value; ~setRegister.value});
	z.view.decorator.nextLine;
};

z.view.decorator.shift(207,-100);
z.ringHi = Button(z.view, 30@30).states_([
			["hi", Color.grey(1,1), Color.blue(0.5, 0.5)],
			["hi", Color.grey(1,1), Color.red(0.9, 0.8)]
		]);
z.view.decorator.shift(-34,30);
z.ringLo = Button(z.view, 30@30).states_([
			["lo", Color.grey(1,1), Color.blue(0.5, 0.5)],
			["lo", Color.grey(1,1), Color.red(0.9, 0.8)]
		]);

z.ringHi.action_({|b| z.ringHiLoState[0] = b.value; ~setHiLo.value});
z.ringLo.action_({|b| z.ringHiLoState[1] = b.value; ~setHiLo.value});
z.ringHiLoState = [0,0];
~setHiLo = {
	z.groupRM.set(\f1amp, z.ringHiLoState[0]);
	z.groupRM.set(\f2amp, z.ringHiLoState[1]);
};

z.ringState = {0}!6;
z.ringButtons = []!6;
z.view.decorator.shift(35,-70);
6.do{|x|
	if (x.even) {
		z.ringButtons[x]  =  Button(z.view, 60@42).states_([
			["RM+", Color.grey(1,1), Color.blue(0.5, 0.5)],
			["RM+", Color.grey(1,1), Color.red(0.9, 0.8)]
		]);
		z.view.decorator.shift(5,0);
	}{
		z.ringButtons[x] = Button(z.view, 60@42).states_([
			["RM-", Color.grey(1,1), Color.blue(0.5, 0.5)],
			["RM-", Color.grey(1,1), Color.red(0.9, 0.8)]
		]);
		z.view.decorator.nextLine;
		z.view.decorator.shift(275, -2);
	};
};
z.ringButtons.do{|x,i| x.action = {|b| z.ringState[i] = b.value; ~rmPitches.value}};
z.view.decorator.shift(140, -125);
z.text2 = StaticText(z.view, 50@20).string_("ord:1").font_(z.fontee);
z.view.decorator.nextLine;
z.view.decorator.shift(415, 20);
z.text3 = StaticText(z.view, 50@20).string_("ord:2").font_(z.fontee);
z.view.decorator.nextLine;
z.view.decorator.shift(415, 20);
z.text3 = StaticText(z.view, 50@20).string_("ord:3").font_(z.fontee);

z.view2.decorator.shift(10,0);
z.rmB = Button(z.view2, 42@40).states_([
		["ON", Color.grey(1,1), Color.red(0.5, 0.5)],
		["OFF", Color.grey(1,1), Color.red(0.9, 0.8)]
	]);
z.rmB.font_(z.font);
z.patt =  Button(z.view2, 42@40).states_([
		["ON", Color.grey(1,1), Color.red(0.5, 0.5)],
		["OFF", Color.grey(1,1), Color.red(0.9, 0.8)]
	]);
z.patt.font_(z.font);
z.telemetry = Button(z.view2, 42@40).states_([
		["ON", Color.grey(1,1), Color.red(0.5, 0.5)],
		["OFF", Color.grey(1,1), Color.red(0.9, 0.8)]
	]);
z.telemetry.font = z.font;
z.telemetry.action = {|b|
	if (b.value == 1) {
		z.moogP = Synth(\processMoog,
			[\in, ~inputBus, \dtime, ~dtime, \mix, ~knobVal[2], \dcy, ~dcy,
				\amp, ~amps[2].dbamp, \speed, ~speed], z.groupE);
	}{
		z.groupE.set(\gate, 0);
	}
};
z.sinusB =  Button(z.view2, 42@40).states_([
		["ON", Color.grey(1,1), Color.red(0.5, 0.5)],
		["OFF", Color.grey(1,1), Color.red(0.9, 0.8)]
	]);
z.sinusB.font_(z.font);
z.sinusB.action = {|b|
	if (b.value == 1) {
		z.playSin = z.sinex.play(z.clockS);
	}{
		z.playSin.stop;
	};
};

z.patt.action = {|b|
	if (b.value == 1) {
		z.playerPatt = z.playPatt.play(z.clocky);
	}{
		z.playerPatt.stop;
	};
};
z.rmB.action = {|b|
	if (b.value == 1) {
		z.playRM = z.rings.play(z.clockRing);
		r {0.25.wait; ~setRegister.value; ~setHiLo.value; ~rmPitches.value}.play;
	}{
		z.playRM.stop;
		z.groupRM.set(\gate, 0);
		z.rings.reset
	};
};

z.view2.decorator.shift(125,0);
z.oscB = Button(z.view2, 60@40).states_([
		["scope", Color.grey(1,1), Color.blue(0.5, 0.5)],
		["scope", Color.grey(1,1), Color.blue(0.9, 0.8)]
	]);
z.oscB.font_(z.font);
z.oscB.action = {|v|
	if (v.value == 1) {
		z.osc = s.scope(~numOuts);
		z.osc.window.bounds = Rect(563, 342, 268, 250);
	}{
		z.osc.window.close;
	};
};
z.meterB = Button(z.view2, 60@40).states_([
		["meters", Color.grey(1,1), Color.blue(0.5, 0.5)],
		["meters", Color.grey(1,1), Color.blue(0.9, 0.8)]
	]);
z.meterB.font_(z.font);
z.meterB.action_{|v|
	if(v.value ==1) {
		z.meter = s.meter;
		z.meter.window.bounds = Rect(1,36,380,230);
	}{
		z.meter.window.close;
	};
};
z.timerB =  Button(z.view2, 60@40).states_([
		["taimer", Color.grey(1,1), Color.blue(0.5, 0.5)],
		["taimer", Color.grey(1,1), Color.blue(0.9, 0.8)]
	]);
z.timerB.font_(z.font);
z.timer = nil;
z.timerB.action_{|v|
	if(v.value ==1) {
		~makeTimer.value;
	}{
		~closeTimer.value;
	};
};

z.view2.decorator.nextLine;


z.view2.decorator.nextLine;
z.view2.decorator.shift(10, 0);
~knobSpec = ControlSpec(0, 1.0, 'lin', 0, 0);
~dtimeSpec = ControlSpec(0.001, 5.0, 'lin', 0, ~dtime, 's');
~speedSpec = ControlSpec(0.05,5.0, 'exp', 0, ~speed, 'Hz');
~speedSet = {|v| ~speed = v; z.moogP.set(\speed, v); };
~setDcy = {|v| ~dcy = v; z.moogP.set(\dcy, v); };
~knobVal = {0.5}!3;  // el segundo no cuenta
~knobSet = {|val| z.moogP.set(\mix, val); ~knobVal[2] = val};
~knobTime = {|v| z.moogP.set(\dtime, v); ~dtime = v};

~lbl = [' inMix', ' dtime',  '  mix', 'speed', ~knobSpec, ~dtimeSpec, ~knobSpec, ~speedSpec];
z.knobs  = []!4;

4.do{|i|
	z.knobs[i] = EZKnob(z.view2,42@80,~lbl[i], ~lbl[i+4]);
	z.view.decorator.shift(15,0);
};

z.view2.decorator.nextLine;
z.view2.decorator.shift(10, 2);

~volSpec = ControlSpec(-inf, 6.0, 'db', 0.005, -inf, 'dB');
~dcySpec =ControlSpec(0.01, 40, 'exp', 0, 5,  's');
~spec = [~volSpec, ~dcySpec, ~volSpec, ~volSpec, -6, ~dtime, -6, -6];


z.volNames = [\ringM, \patts, \moog, \sines];
z.volNames.do{|x,i|
	z.vols[i] = EZSlider(z.view2, 42@230, " " ++ x, ~spec[i], initVal: ~spec[i+4],
		unitWidth: 30, numberWidth:60, layout: \vert, margin: 3@3);
	z.vols[i].setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, Color.yellow, nil, nil, Color.grey(0.7));
	z.vols[i].font = z.fontee;
};

z.groups = [z.groupRM, z.groupS, z.groupE, z.groupT];
~setAmps = z.groups.collect({|x, i|
		{|val| x.set(\amp, val.value.dbamp); ~amps[i] = val.value}
});

~ampSines = -6;
z.vols[0].action = {|v| ~setAmps[0].value(v.value)};
//z.vols[1].action = {|v| ~setAmps[1].value(v.value)};
z.vols[1].action = {|v|  ~setDcy.value(v.value) };
z.vols[2].action = {|v| ~setAmps[2].value(v.value)};
z.vols[3].action = {|v| z.groupS.set(\amp,  v.value.dbamp); ~ampSines = v.value};

z.view2.decorator.nextLine;
z.view2.decorator.shift(200, -320);
~tempoSpec = ControlSpec(1, 900, \exp, 1, 60, 'bpm');
~tempoMidi =  ControlSpec(1, 500, \exp, 1, 60, 'bpm');
~tempoSinesS = ControlSpec(0.5, 300, 1, 60, 'bpm');

z.tempoPatts= EZSlider(z.view2, 320@22, "patts ", ~tempoMidi, initVal: 60,
		unitWidth: 32, numberWidth:35, labelWidth: 40, layout: \horz, margin: 3@3);
z.tempoPatts.font = z.fonty;
z.tempoPatts.setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, Color.yellow, nil, nil, Color.grey(0.7));
z.tempoPatts.action = {|v|
	z.clocky.tempo = v.value/60;
	z.groupE.set(\speed, v.value.explin(1,900, 0.01, 2));
};

z.view2.decorator.nextLine;
z.view2.decorator.shift(200,0);

z.tempoRM = EZSlider(z.view2, 320@22, " RM ", ~tempoSpec, initVal: 60,
	unitWidth: 32, numberWidth:35, labelWidth: 40, layout: \horz, margin: 3@3);
z.tempoRM.font = z.fonty;
z.tempoRM.setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, Color.yellow, nil, nil, Color.grey(0.7));


z.tempoRM.action = {|v| z.clockRing.tempo = v.value/60};

z.view2.decorator.nextLine;
z.view2.decorator.shift(200,0);
z.tempoSines= EZSlider(z.view2, 320@22, "sines", ~tempoMidi, initVal: 60,
		unitWidth: 32, numberWidth:35, labelWidth: 40, layout: \horz, margin: 3@3);
z.tempoSines.font = z.fonty;
z.tempoSines.setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, Color.yellow, nil, nil, Color.grey(0.7));
z.tempoSines.action = {|v|
	z.clockS.tempo = v.value/60;
};

z.view2.decorator.nextLine;
z.view2.decorator.shift(200,10);

//z.meters = ServerMeterView(s, z.view2, 50@100, 4, 4);
//ServerMeterView.view
z.scope = FreqScopeView(z.view2, Rect(0, 70, 320, 240));
z.scope.background = Color(0.1, 0.1, 0.15, 0.9);
z.scope.active_(true);
z.scope.freqMode_(1);
//z.scope.dbRange_(48);
z.scope.inBus = ~outScope;

// en el tercer composite view: input#, #of Outputs, A440, 11, 13, 7/6, etc, meter, timer

z.patterns= [\lin,\ovt, \Nn, \rnd, \ovn, \Tn];
~currPatt = 0;
~currFilt = 0;
~currPrimes = [1,1,0,0,0,0,0];


z.pattButts= z.patterns.collect{|x,i|
	Button(z.view3, 45@45).states_([
		[x, Color.grey(1,1), Color.red(0.5, 0.5)],
		[x, Color.grey(1,1), Color.red(0.9, 0.8)]
]).action_({|b|
		if (b.value == 1) {
			//~setPatts.value(i);
			~currPatt = i;
			~setPaxx.value(~currPatt, ~currFilt, ~currPrimes);
	}{
		};
	});
};

~setPatts = {|idx = 0|
	SystemClock.sched(0, {
		~pitches.array = ~harmonies[idx];
//		 ~durs.array =  ~durations[idx];
	});
	z.pattButts.do{|x,i| if (i != idx) {x.valueAction = 0}};
};
// init #1:
z.pattButts[0].valueAction = 1;

z.view3.decorator.shift(133);
z.resetPats = Button(z.view3, 45@45).states_([
	['reset', Color.grey(1), Color.yellow(0.7, 0.9)]])
.action_({
	thisProcess.interpreter.executeFile(~path++"/pattsMoog.scd");
	~setPatts.value(~currPatt);
	\reseteao.postln});

z.view3.decorator.nextLine;


// hacer un Plazy con sequencias que vayan de un min a max de notas y luego silencio

z.playPatt = Pbind(
	\freq, Pseq(~pitches, inf),
	\dur, Pfunc{|e| var d = ~durPatt.next; if (d.notNil) {d} {0.15}},
	// \type, Pfunc{  [\midi, \r].wchoose([1-~resty,~resty])}.trace,
	\phrase, Pn(Plazy{|e| var list, length = rrand(~phrase[0], ~phrase[1]);
		list = {\midi}.dup(length)++ {\w}.dup(rrand(~phrase[1]-length, ~phrase[0]+length));
		Pseq(list, 1);
	}, inf),
	\type, Pfunc{|e| if (~phraseFlag) { if (e.phrase == \w) {\r.post; \r}{\m.post; e.phrase}}{\midi} },
	\midiout, m,
	\posteo, Pfunc{|e| e.use{ ~freq.value.asNote.postln}},
	\amp, Pwhite(0.01, 1.0),
	\legato, Pfunc{ rrand(~legato[0], ~legato[1])},
	\bend, Pfunc{|e|
		if (e.type != \r) {
			e.use{
				~bend= (~freq.value.cpsmidi.frac*682.666).round(1);
				m.bend(0,8192+~bend)
			};
		}{  \nada};
	 }
);

z.view3.decorator.nextLine;
z.hnames = [\full, \harm, \timb, \octR, \sort, \abun, \prime];
z.harmsB = z.hnames.collect{|x, i| Button(z.view3, 45@22)
	.states_([
		[x, Color.grey(1,1), Color.magenta(0.5, 0.5)],
		[x, Color.grey(1,1), Color.red(0.9, 0.8)]])
	.action_({|b|
		if (b.value == 1) {
			~currFilt = i;
			~setPaxx.value(~currPatt, ~currFilt, ~currPrimes);
		};
	});
};

z.harmsB[0].value = 1;

z.primeB = Array.primes(17).collect{|x,i|
	Button(z.view3, 22@22).states_([
		[x.asString, Color.grey(1,1), Color.yellow(0.5, 0.5)],
		[x, Color.grey(1,1), Color.yellow(0.9, 0.8)] ])
	.action_({|b|
		if (b.value == 1) {
			~currPrimes[i] = 1;
		}{
			~currPrimes[i] = 0;
		};
		~setPaxx.value(~currPatt, ~currFilt, ~currPrimes);
	};
)};

z.primeB[0].valueAction =1;
z.primeB[1].valueAction =1;

z.view3.decorator.nextLine;


~durN = [\puls, \tupl, \rand, \stut, \shuf, \okk, \accl, \decl];
z.durB = ~durN.collect{|x, i|
	Button(z.view3, 45@22).states_([
		[x, Color.grey(1,1), Color.green(0.5, 0.7)],
		[x, Color.grey(1,1), Color.yellow(0.8, 0.8)]])
	.action_({|b|
		if (b.value == 1) {
			~durPatt  = ~durations[i];
			z.durB.do{|x, j| if (j != i) {x.value= 0}};
		};

	});
};
~durPatt =~durations[0];
z.durB[0].value = 1;



~resetInOuts = {
	\aquilesSerdan.postln;
	"/Syns.scd".loadRelative;
	"/funcs.scd".loadRelative;
	z.groupScope.freeAll;
	r {
		0.2.wait;
		z.mixScope = Synth(\mixScope, [\out, ~outScope], z.groupScope);
	}.play;
};
z.view3.decorator.nextLine;
//z.view3.decorator.shift(0, 2);
~inouts = ControlSpec(0, 75, \lin, 1);
z.numOutsN = EZNumber(z.view3, 85@30, "numOuts ", ~inouts,
	{|v|~numOuts = v.value.asInteger; ~resetInOuts.value},
	~numOuts, labelWidth: 10, numberWidth: 30);
z.numOutsN.setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, 			Color.yellow, nil, nil, Color.grey(0.7));
z.numOutsN.font = z.fontee;

~fundspec = ControlSpec(20, 20000.0, 'exp', 0, ~fundamental, 'Hz');

z.fundamB  = EZNumber(z.view3, 85@30, "fund ", \freq.asSpec.step_(0.2),
	{|v| ~fundamental= v.value; ~setPaxx.value(~currPatt, ~currFilt, ~currPrimes); ~calcRMs.value; ~rmPitches.value},
	~fundamental, labelWidth: 15, numberWidth: 50);
z.fundamB.setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, Color.yellow, nil, nil, Color.grey(0.7));
z.fundamB.font = z.fontee;
//z.fundamB.numberView.step = 0.1

~legatoSpec = ControlSpec(0.01, 1.05, 'lin', 0, 0.75);
~legato = [0.75,1];
z.legato = EZRanger(z.view3, 342@30, "legato   ", ~legatoSpec, initVal: ~legato,
		unitWidth: 5, numberWidth:40, labelWidth: 42, layout: \horz, margin: 3@3);
z.legato.round_(0.01);
z.legato.setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, Color.yellow, nil, nil, Color.grey(0.7));
z.legato.font = z.fontee;
z.legato.action = {|b| ~legato = b.value; };

z.view3.decorator.nextLine;
z.view3.decorator.shift(148,0);
~phraseFlag = false;
z.phraseB = Button(z.view3, 25@24).states = [  ["∙", Color.black, Color.green], ["X", Color.red, Color.black]];
z.phraseB.action = {|b| ~phraseFlag = b.value.asBoolean};

~phraseSpec = ControlSpec(1,40, 'lin', 1, 3);
~phrase = [3, 10];
z.phrase = EZRanger(z.view3, 342@24, "phrase    ", ~phraseSpec, initVal:~phrase,
		unitWidth: 5, numberWidth:40, labelWidth: 50, layout: \horz, margin: 3@3);
z.phrase.round_(0.01);
z.phrase.setColors(Color.grey, Color.white, Color.grey(0.7), Color.grey, Color.white, Color.yellow, nil, nil, Color.grey(0.7));
z.phrase.font = z.fontee;
z.phrase.action = {|b| ~phrase = b.value.asInteger; };


z.w.front;

z.w.onClose = {
	z.scope.kill;
	z.groupA.free;
	z.groupS.free;
	z.groupE.free;
	z.groupScope.free;
	z.buffers.do{ x.free};
	s.freeAll;

	if (z.timer.notNil){~closeTimer.value};
	if (z.osc.notNil){z.osc.window.close};
	if (z.meter.notNil){z.meter.window.close};
	\saleBye.postln;
};

~makeTimer = {
	if (z.timer.notNil) { z.timer.startTime = thisThread.seconds
	}{
		z.timer = Chronometer(115,211,20,"tempus",600,110);
	};
};
~closeTimer = {z.timer.w.close; z.timer = nil};

~update = SkipJack(
	{
//		\running.postln;
		z.vols[0].value = ~amps[0];
		z.vols[1].value = ~dcy;
		z.vols[2].value = ~amps[2];
		z.vols[3].value = ~ampSines;
		z.tempoPatts.value= z.clocky.tempo*60;
		z.tempoRM.value = z.clockRing.tempo*60;
		z.tempoSines.value = z.clockS.tempo*60;
		z.knobs[0].value = ~knobVal[0];
		z.knobs[1].value = ~dtime;
		z.knobs[2].value = ~knobVal[2];
		z.knobs[3].value = ~speed;
	}, 0.075, name: "wui"
).play;


// ~update = SkipJack(
// 	{
// 		//		\running.postln;
// 		z.vols[0].value = ~amps[0];
// 		z.vols[1].value = ~dcy;
// 		z.vols[2].value = ~amps[2];
// 		//		z.tempoSinus.value = z.clocky.tempo*60;
// 		z.tempoRM.value = z.clockRing.tempo*60;
// 		//		z.inputGain.value = ~inGain;
// 		// z.tuneVol.value = ~tuneVol;
// 		// guajezt:
// 		w.fader[1].value = w[\pedalVal].linlin(18,127,0, 127);
// 		w.fader[0].value = w[\faderVals][0];
// 		w.fader[2].value = w[\faderVals][1];
// 		z.knobs[0].value = ~knobVal[0];
// 		z.knobs[1].value = ~dtime;
// 		z.knobs[2].value = ~knobVal[2];
// 	}, 0.015, name: "wui"
// ).play;



//~update.stop
//65.4.asNote