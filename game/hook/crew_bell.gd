extends AudioStreamPlayer3D
## A short metal impact at the struck hull. Local crew can also subscribe to crew_alert.
func _init() -> void:
	var wave := AudioStreamWAV.new()
	wave.mix_rate = 22050
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	var pcm := PackedByteArray()
	pcm.resize(22050)
	for i: int in 11025:
		var t := float(i)/wave.mix_rate
		var ring := sin(TAU*328*t)+0.53*sin(TAU*871*t)+0.22*sin(TAU*1593*t)
		pcm.encode_s16(i*2,roundi(16000*ring*exp(-11*t)))
	wave.data = pcm
	stream = wave
	unit_size = 6
	finished.connect(queue_free)
