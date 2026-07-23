~calcRMs = {
	~str = [[1,1],[3,2],[5,3],[7,5],[11,7]];
	~frq = ~str.collect{|x| x.ratioToFreq(~fundamental)};
	~pairs = ~frq.powerset.reject{|x| x.size != 2};
	~rmP = ~pairs.collect{|x| x.sum}; // ring +
	~rmM = ~pairs.collect{|x| x.maxItem - x.minItem}; // ring -
	//~str.allTuples
	~pairsP = ~str.powerset.reject{|x| x.size != 2}; // proportions
	~rmPP = ~pairsP.collect{|x| x[0].ratioAdd(x[1])}; // ring +
	~rmPM  = ~pairsP.collect{|x| x[0].ratioSub(x[1])}; // ring -
	~allP = (~rmPP ++ ~rmPM).ratioSort;
	~allF = ~allP.collect{|x| x.ratioToFreq(~fundamental)};

	//second order RM
	~soPairs = ~rmP.removeDuplicates.sort.powerset.reject{|x| x.size != 2};
	~rmSOP = ~soPairs.collect{|x| x.sum}.removeDuplicates;
	~rmSOM = ~soPairs.collect{|x| (x.maxItem - x.minItem).round(0.00001)}.removeDuplicates;

	//third order RM
//	~toPairs = ~rmSOP.removeDuplicates.sort.powerset.reject{|x| x.size != 2};
//	~rmTOP = ~toPairs.collect{|x| x.sum.round(0.000001)}.removeDuplicates;
//	~rmTOM = ~toPairs.collect{|x| (x.maxItem-x.minItem).round(0.00001)}.removeDuplicates;
//	~rmTOM.removeAllSuchThat{|x| x < 20};
	~rmTOM = [];
	~combinedRM = [~rmP, ~rmM, ~rmSOP, ~rmSOM, ~rmTOP, ~rmTOM];
};

~calcRMs.value;

~notes = List[\rest];
~hi = List[\rest];
~lo = List[\rest];
~rmPitches = {
		var notes = z.ringState.collect{|x,i| if (x.asBoolean){ ~combinedRM[i]}};
		notes = notes.flat.select{|x| x.notNil};
		~notes.array = (notes);
		if (~notes.isEmpty) {~notes.array = [\rest]};
		~hi.array = (notes*3).collect{|x| {x >15000}.while{x = x/2};x};
		~lo.array = notes/16;
		if (~hi.isEmpty) {~hi.array = [\rest]};
		if (~lo.isEmpty) {~lo.array = [\rest]};
};

~ampGammatone = 1.5;
~setRegister = {
	z.groupRM.setn(\amps, z.registerState * ~ampGammatone);
};

// sine, rm, telemetry, tune, input
~amps =  {-6.dbamp}!3;
~ampSinex = -6.dbamp;
~ampRingMod = -6.dbamp;

//generador de notas para ringM

// rings que use proporciones más básicas como freqs de RM
z.rings = Pmono(\pensil,
	\prefreq1, Pxrand(~hi, inf),
	\prefreq2, Pxrand(~lo, inf),
	\freq1, Pfunc{|e| if (~notes[0] == \rest) {\rest}{e.prefreq1}},
	\freq2, Pfunc{|e| if (~notes[0] == \rest) {\rest}{e.prefreq2}},
	\amp, Pfunc{ ~amps[0].dbamp},
	\dur, Pwhite(0.45, 0.75),
	\inGain, Pfunc{~inGain},
	\speed, Pfunc{ ~speed},
	\group, z.groupRM
);

z.sinex = Pbind(\instrument, \SineH,
	\prefreq,  Pfunc{rrand(3,7).collect{~pitches.choose}.removeDuplicates}.trace,
	\freq, Pfunc{|e| if (~pitches[0] == \rest) {\rest}{e.prefreq}},
//	\dur, Pwhite(1.0, 5.0, inf),
	\dur, Pfunc{|e| var d = ~durPatt.next; if (d.notNil) {d} {0.15}},
	// \type, Pfunc{  [\midi, \r].wchoose([1-~resty,~resty])}.trace,
	\phrase, Pn(Plazy{|e| var list, length = rrand(~phrase[0], ~phrase[1]);
		list = {\midi}.dup(length)++ {\w}.dup(rrand(~phrase[1]-length, ~phrase[0]+length));
		Pseq(list, 1);
	}, inf),
	\type, Pfunc{|e| if (~phraseFlag) { if (e.phrase == \w) {\r.post; \r}{\m.post; e.phrase}}{\note} },
	\legato, Pfunc{ rrand(~legato[0], ~legato[1])*2.25},
	\speed, Pfunc{ ~speed},
	\strum, Pwhite(0.0, Pkey(\dur),inf),
	\root, Pfunc{ ~fundamental},
	\type, Pwrand([\note, \rest], [0.7, 0.3], inf),
	\amp, Pfunc{rrand(~ampSines.dbamp/2,~ampSines.dbamp)},
	\group, z.groupS
);
z.clocky = TempoClock(1);
z.clocky.permanent = true;
z.clockRing = TempoClock(1);
z.clockRing.permanent = true;
z.clockS= TempoClock(1);
z.clockS.permanent = true;





