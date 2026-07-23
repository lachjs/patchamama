SynthDef(\mixMoogs, {|out = 70, in1 = 8, in2 = 9, fade = 0.5|
	var sig, in3 = 10;
	sig = Mix([In.ar(in1)*(1-fade), In.ar(in2)*fade, In.ar(in3)]);
//	sig = Mix([Mix([In.ar(in1), In.ar(in1+1)]) * (1-fade), Mix([In.ar(in2), In.ar(in2+1)]) * fade]);
	Out.ar(out, sig);
}).add;

SynthDef(\processMoog, {|in = 9, out = 0, mix = 0.4, gate = 1, dtime = 2.0, dcy = 2.0,
	amp = 0.5, speed = 0.05|
	var input, sig, env;
	env = Linen.kr(gate, 0.1, 1, dcy, 2);
	input = In.ar(in, 1);
	sig = 2.collect{|i|
	var d = AllpassC.ar(input, 6.25*(i+1),
		Lag3.kr(dtime, 0.125) * Rand(0.75, 1.25),
		dcy * Rand(0.5*(i+1), 2.5*(i+1)).neg);
		d = Mix([input * (1-mix), (d - input) * mix]);
		//d = SinOsc.ar(~fund) ring3: d;
		d
	};
	d = Median.ar(3, d);
//	PanW.ar(sig[0] * env, LFNoise2.kr(speed).range(0,1.0), 2, [0,3,1,2]);
	Out.ar(out, PanAz.ar(~numOuts, sig.sum * env,
		LFTri.kr(speed/Rand(3, 7.0), Rand( 0, 4.0) * TChoose.kr(Dust.kr(0.25), [-1, 1])), amp));
//	PanW.ar(sig[1] * env, LFNoise2.kr(speed.neg).range(0,1.0), 2, [0,3,1,2]);
// Out.ar(out, PanAz.ar(~numOuts, sig[1] * env, LFNoise2.kr(speed), amp));
//	Out.ar(out, PanAz.ar(~numOuts, sig[1] * env, LFTri.kr(speed/Rand(2, 6.0), Rand( 0, 4.0) * TChoose.kr(Dust.kr(0.25), [-1, 1])), amp));
}).add;

SynthDef(\mixScope, {|out = 50|
	var sig = In.ar(~firstOut, ~numOuts);
	Out.ar(out, Mix(sig));
}).add;
~filterFreqs = [125, 360, 700, 3500,6000];
~bands = [185, 380, 3000, 2500, 12000];
~compensate = [0.7, 0.5, 0.4, 0.3, 0.1];

SynthDef(\pensil, {
	|freq1 = 320, freq2 = 496, out = 14, amp = 0.5, speed = 0.05, sinA = 0.8,
	gate = 1, dur = 1, inGain = 1, f1amp = 1, f2amp = 1|
	var env, sig, in, rm, filter, ampc;
	var freqs, amps, rings, sinLo, sinHi;
	amps = Control.names([\amps]).kr({0.0}!5);
	env = EnvGen.ar(Env.asr(1.5, 1, 4.5), gate, doneAction:2);
	in = In.ar(~inputBus) * Lag.kr(inGain, 0.01);
//	in = LeakDC.ar(in, 0.9);
//	ampc = AmpComp.kr(freq1, 35, 0.2);
//in = GrainIn.ar(1, Dust.ar(TRand.kr(0.15, 5,Impulse.kr(speed))), TRand.kr(0.01, 0.5, Dust.ar(TRand.kr(0.1, speed, Impulse.kr(speed)))), in);
	in = GrainIn.ar(1, Dust.ar(TRand.kr(0.15, 5,Impulse.kr(speed))), TRand.kr(0.01, 0.5, Impulse.ar(speed)), in);
	in = FreeVerb.ar(in.tanh, 0.7, 0.9,0.0,1).tanh;
	sinHi = SinOsc.ar(Lag.kr(freq1, Rand(0.01, 0.05)), 0, f1amp);
	sinLo = SinOsc.ar(Lag.kr(freq2, Rand(0.01, 0.05)), 0, f2amp);
	sig = Mix([sinHi, sinLo]);
	rm = Mix(sig * in);
//	rm = GrainIn.ar(1, Dust.ar(TRand.kr(0.1, 10,Impulse.kr(0.02))), TRand.kr(0.1, 0.9, Dust.ar(TRand.kr(0.1, speed, Impulse.kr(speed)))), rm);
	rm = rm.tanh;
	filter = ~filterFreqs.collect{|x,i|
		Gammatone.ar(rm, x, ~bands[i], amps[i] * ~compensate[i])
	};
//	filter = Mix(filter);
	filter.do{|x|
		Out.ar(out, PanAz.ar(~numOuts, x * env, LFNoise2.kr(speed/5, 2, 1), amp * 2.5));
	};
}).add;


SynthDef(\sinn, {|freq = 320, out = 0, amp = 0.1, speed = 1, dur = 1, gate = 1, pan = 0, root = 350|
	var sig, env, ampc;
	env = EnvGen.ar(Env.asr(Rand(0.1, 0.75), 0.25, Rand(0.4,2) * dur),gate,doneAction:2);
	sig = SinOsc.ar(freq, 0, amp );
	ampc = AmpCompA.kr(freq, root);
	Out.ar(out, PanAz.ar(~numOuts, sig * env * ampc, LFNoise2.kr(speed/5, 2, 1), amp));
}).add;


SynthDef(\sinnSubH, {|freq = 320, out = 0, amp = 0.1, speed = 1, dur = 1, gate = 1, pan = 0, root = 350|
	var sig, env, ampc;
	env = EnvGen.ar(Env.asr(Rand(0.1, 0.75), 0.25, Rand(0.4,2) * dur),gate,doneAction:2);
	sig = SinOsc.ar(freq, 0, amp );
	ampc = AmpCompA.kr(freq, root);
	Out.ar(out, PanAz.ar(~numOuts, sig * env * ampc, LFNoise2.kr(speed/5, 2, 1), amp));
}).add;

SynthDef(\SineH, {|freq = 440, gate = 1, pan = 0, speed = 0.5, numSpkrs = 8,
								amp = 0.1, out = 0, timb1 = 0, timb2 = 0, dur = 8|
		var sig, env, r2;
		env = EnvGen.kr(Env.adsr(LFNoise1.kr(0.1, 0.5, 1.5, 0.25), 0.3,
			0.7, LFNoise2.kr(0.2, 5, 1),1, 4 ),gate, doneAction:2);
	sig = Mix.new(SinOsc.ar(
				Lag2.kr(freq, 0.1)+[0, Rand(-0.5,0.0) * (0.5 *2), Rand(0.0,0.5) * (0.7*2)], 0));
	r2  = sig * FreeVerb.ar(RLPF.ar(Saw.ar(freq), freq * 5, 0.05), 1, 1, 0);
		sig = Mix( [sig * 0.25, (
				r2 ring1: PMOsc.ar(freq, freq * 3/2 * 6, XLine.ar(0, 20,dur), 0, 0.1)
			) * 0.75 ]);
		sig = CombC.ar(sig, 0.5, 0.5, 5.0, 0.7);
		OffsetOut.ar(out,
			PanAz.ar(~numOuts,
				sig * env * AmpComp.ir(freq, 45, 0.5),
				pan + LFSaw.kr(speed + Rand(0, speed/2), pan, (IRand(0, 1) * 2 - 1)),
				Lag.kr(amp, 1.0) * 0.15, 2)
		);
}).add;


SynthDef(\telemetry, {|buf = 0, rate = 1, out = 2, pan = 0, speed = 0.01, amp = 0.5,
	phase = 0, neg = 1, del = 0.1, fbAmp = 0.5, dlAmp = 0.5, decay = -0.01, gate = 1|
	var sig, fb, dl, env;
	env = EnvGen.kr(Env.asr(0.1, 1, Rand(5,15)), gate, doneAction:2);
	sig = PlayBuf.ar(1, buf, rate, loop:1);
	fb = Mix(InFeedback.ar(0,2));
	dl = AllpassL.ar(fb * 0.0, 3.75, decay);
	sig = Mix([sig, fb * fbAmp, dl * dlAmp]) * env;
	Out.ar(~firstOut, PanAz.ar(~numOuts,Limiter.ar(sig * amp * 0.7, 0.8),
					(LFTri.ar(speed, phase, 1, 0)*neg).range(0.0, 2.0),	 amp, 2, 0));
}).add;

SynthDef(\sawtune, {|freq = 440, amp = 0.5, out = 0, dur = 1, gate =1|
	var sig, env;
	env = EnvGen.ar(Env.asr(Rand(0.05, 0.4), 0.5, Rand(0.4,2) * dur),gate,doneAction:2);
	sig = Saw.ar(freq, amp);
	Out.ar(out, PanAz.ar(~numOuts, sig * env, Rand(0.0, 2.0), amp));
}).add;

