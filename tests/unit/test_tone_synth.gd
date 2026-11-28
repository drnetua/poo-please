extends RefCounted
## ToneSynth placeholders: a cue's length and rate, not silent, tunes loop.

func run(t: Callable) -> void:
    var c := SoundCue.new()
    c.id = &"test"
    c.hz = 440.0
    c.seconds = 0.25
    var w := ToneSynth.make(c)
    t.call(w.mix_rate == ToneSynth.RATE and w.format == AudioStreamWAV.FORMAT_16_BITS, "16-bit at the synth rate")
    t.call(w.data.size() == int(0.25 * ToneSynth.RATE) * 2, "length follows the cue")
    var loud := 0
    for i in range(0, w.data.size(), 2):
        loud = maxi(loud, absi(w.data.decode_s16(i)))
    t.call(loud > 1000, "not silent")
    t.call(w.loop_mode == AudioStreamWAV.LOOP_DISABLED, "a sound effect does not loop")
    var m := SoundCue.new()
    m.notes = PackedFloat32Array([440.0, 550.0, 660.0, 550.0])
    m.bpm = 120.0
    var loop := ToneSynth.make(m)
    t.call(loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_end == loop.data.size() / 2, "a tune loops")
    t.call(loop.data.size() == int(0.5 * ToneSynth.RATE) * 4 * 2, "one beat per note")
