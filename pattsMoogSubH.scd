
// generate Nn for A5

// ~hLevels = [[2,1],[3,1],[5,1],[7,1],[9,1],[11,1],[13,1],[15,1],[17,1]];
// ~novaroF = ~hLevels.collect{|x| 7.collect{|y| x.novaroF(y)}};
// ~novaroR = ~hLevels.collect{|x| 7.collect{|y| x.novaroR(y)}};
// ~novaroC = ~hLevels.collect{|x| 7.collect{|y| x.novaroC(y)}};
// ~novaroG = ~hLevels.collect{|x| 7.collect{|y| x.novaroG(y, [11,1])}};
// // E, G, B, D, A
// ~tonics = [52, 55, 59, 62, 57,60, 63, 66, 65].midicps;
// //(1..7).permute(5000)
//
// ~nO = [
// 	[[1,2,3,4,5],[2,3,4,5,1],[3,4,5,1,2],[4,5,1,2,3],[5,1,2,3,4]],
// 	[[5,4,3,2,1],[4,3,2,1,5],[3,2,1,5,4],[2,1,5,4,3],[1,5,4,3,2]]
// ];
//
// ~nT = [
// 	[[3,2,5,4,1],[4,3,1,5,2],[5,4,2,1,3],[1,5,3,2,4],[2,1,4,3,5]],
// 	[[2,5,4,1,3],[3,1,5,2,4],[4,2,1,3,5],[5,3,2,4,1],[1,4,3,5,2]],
// 	[[5,4,1,3,2],[1,5,2,4,3],[2,1,3,5,4],[3,2,4,1,5],[4,3,5,2,1]],
// 	[[4,1,3,2,5],[5,2,4,3,1],[1,3,5,4,2],[2,4,1,5,3],[3,5,2,1,4]],
// 	[[1,3,2,5,4],[2,4,3,1,5],[3,5,4,2,1],[4,1,5,3,2],[5,2,1,4,3]]
// ];
//
// ~nN = [
// 	[[3,4,1,2,5],[4,5,2,3,1],[5,1,3,4,2],[1,2,4,5,3],[2,3,5,1,4]],
// 	[[4,2,5,1,3],[5,3,1,2,4],[1,4,2,3,5],[2,5,3,4,1],[3,1,4,5,2]],
// 	[[3,5,1,4,2],[4,1,2,5,3],[5,2,3,1,4],[1,3,4,2,5],[2,4,5,3,1]],
// 	[[1,4,5,2,3],[2,5,1,3,4],[3,1,2,4,5],[4,2,3,5,1],[5,2,4,1,2]],
// 	[[4,5,3,1,2],[5,1,4,2,3],[1,2,5,3,4],[2,3,1,4,5],[3,4,2,5,1]]
// ];
//
// // #1
//
// ~tonicsR = [1, 5/4, 4/5, 8/7, 7/8, 2/3, 3/2];
// ~serie1 = 6.collect{|i| ~novaroC.flop[7.rand][(0..6).permute(7.factorial.asInteger.rand)]};
// ~serieT = 6.collect{|i| ~tonicsR[(0..5).permute(9.factorial.asInteger.rand)]};
// ~cadaT= []!6;
// ~serie1.collect{|x,i| ~cadaT[i] = x.flop};
// ~instr = []!6;
// ~cadaT.do{|x,i| 6.do{|j|~instr[j] = ~instr[j] ++ x[j]}};
// // hacerlo:
// ~prueba = 6.collect{|i|~instr.collect{|y,j| y.ratioToFreq(~serieT[i].wrapAt(j))}};
// //~pruebaPS = ~prueba[1].flatten.rationalize;
// //~harm1 = PitchSet.with(~pruebaPS);
// //~harm1.setT.ratioToFreq(~tonics).flat;
// ~harmo = ~prueba.flatten * ~tonics[2];
//
// // #2
// ~makeNn2 = {|nn,tonics|
// 	var serie = []!5, tn = []!5, instr = []!5, lines, durs = []!5;
// 	5.do{|i|
// 		serie[i] = 5.collect{|j| ~novaroR.flop[nn[1][j]-1][~nT[i][j]-1]};
// 	};
// 	tn = serie.collect{|s| s.collect{|x| x}};
// 	instr = tn.collect{|t| t.do{|x,i| 5.do{|j| instr[j] = instr[j] ++ x[j]}}};
// 	lines = instr.collect{|bunch|
// 		bunch.collect{|lineas|
// 			lineas.flatten.collect{|line|
// 				line.reduceOctave.ratioToFreq
// 				// line.ratioToFreq
// 			};
// 		};
// 	};
// };
// y = ~makeNn2.value(~nN, ~tonics);
// ~tonicas = [];
// 5.do{|i| 5.do{|j|~tonicas = ~tonicas.add( ~tonics[~nN[i][j]] )   }};
// ~tonicas = ~tonicas.flat;
// ~durex = y.flatten.collect{|x| x.collect{|y| y.size}};
// ~eneN = y.flat.collect{|x, i| 	var idx = i.div(10); x * ~tonicas.wrapAt(idx)};
//
// // #4
// ~rrandy = Array.rand(180, 0.3, 20).barkToFreq;
// ~hseries = (64.midicps/6) * (1..64);
// ~randy = ~rrandy.collect{|x| x.nearestInList(~hseries)};
//
// // #5
// ~updown =  Array.series(42, 19.midicps, 19.midicps);
// ~updown = ~updown.reverse ++ ~updown;
// // h = PitchSet.with((1..42).collect{|x| [x,1]});
// //h.reducedRatios
// //h.timbralSet;
// //h.harmonicSet;
// // h.sort
// // h.selectPrime
// // h.separateIntoPrimes
//
//
// // #6
// ~makeTn = {|nn,tonics|
// 	var serie = []!5, tn = []!5, instr = []!5, lines, durs = []!5;
// 	5.do{|i|
// 		serie[i] = 5.collect{|j| ~novaroG.flop[nn[1][j]-1][~nN[i][j]-1]};
// 	};
// 	tn = serie.collect{|s| s.collect{|x| x}};
// 	instr = tn.collect{|t| t.do{|x,i| 5.do{|j| instr[j] = instr[j] ++ x[j]}}};
// 	lines = instr.collect{|bunch|
// 		bunch.collect{|lineas|
// 			lineas.flatten.collect{|line|
// 				//line.reduceOctave.ratioToFreq
// 				line.ratioToFreq
// 			};
// 		};
// 	};
// };
// x = ~makeTn.value(~nT, ~tonics);
// ~toncs = [];
// 5.do{|i| 5.do{|j| ~toncs = ~toncs.add(~tonics[~nT[i][j]])   } };
// ~toncs = ~toncs.flat;
// ~eneT = x.flat.collect{|x,i| var idx = i.div(30); x * ~toncs.wrapAt(idx)};
//


~hdurs =[1, 0.75, 0.5, 0.4, 0.333, 0.2, 1.66666];
~durations = [
	Pseq([0.5], inf).asStream,
	PdurStutterM(Pxrand((3..11), inf),
		Prand(~hdurs, inf),
		Pwhite(4,12)).asStream,
	Pxrand(~hdurs, inf).asStream,
	PdurStutter(Prand((4..11), inf),
		Pxrand( (~hdurs *3)++ (~hdurs * 5), inf)).asStream,
	Pxrand([1/8,1/5,1/6, 1/71/2]*10, inf).asStream,
	Pwrand([1,0.5, 0.25], [0.55, 0.3, 0.15], inf).asStream,
	Pn(Pgeom(0.2, 10**(1/25), 27)++Pgeom(2, (10**(1/25)).reciprocal, 27), inf).asStream,
	Pn(Pgeom(1/3, 3**(1/16), 18)++Pgeom(1, (3**(1/16)).reciprocal, 18), inf).asStream
];

// endTempo/startTempo**(t/T) (T = total time, s = @time t)
// ej: final: 160, inicial: 80, dur = 10s; 1/(2**(1/10))

// ~harmonies = [
// 	// ~harm1.ratios.ratioToFreq(~tonics).flat,
// 	~harmo.flatten,
// 	Array.series(64,28.midicps,28.midicps),
// 	~eneN,
// 	~randy,
// 	~updown,
// 	~eneTr
// ];


~setPaxx = {|idx, filt, primes|
		var hpatt, dict, primeArray, primeSize;
	[idx, filt, primes].postln;
	dict = ~harmonyx[idx];
	primeArray = [dict.two, dict.three, dict.five, dict.seven, dict.eleven,
			dict.thirteen, dict.seventeen];
	primeSize = primeArray.flatten(1).size;
	if (primes.sum == 0) { primes = [1,1,0,0,0,0,0]; ~currPrimes = primes;
		z.primeB[0].valueAction =1;
		z.primeB[1].valueAction =1;
	};
	hpatt = switch(filt,
		0,  {dict.full},
		1,  {dict.harm},
		2,  {dict.timb},
		3, {dict.octR},
		4, {dict.sort},
		5, {dict.abun},
		6, { primes.collect{|x, i|
			if (x == 1) {primeArray[i]}{}}.select{|x| x.notNil}.lace(primeSize)}
		);
	SystemClock.sched(0, {~pitches.array = hpatt.ratioToFreq(~fundamental)});
    z.pattButts.do{|x,i| if (i != idx) {x.valueAction = 0}};
	z.harmsB.do{|x,i| if (i != filt) {x.valueAction = 0}};
	~cac = hpatt
};

// falta: boton o input para tónica/tónicas
// contol midi (cómo?)
// registro central para reducción de octavas
// hacer algo con abun cuando no tiene nada. YA
// silencios (densidades): otro ezranger
// legato control (EZRanger) YA
// primos sorteados o no? cómo? interlaceados?? YA
// checar registros de todo (y tónicas)