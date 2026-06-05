;	@com.wudsn.ide.lng.mainsourcefile=PixelDreamsRedux.asm

	.enum sound_quality
	full = 1
	half = 2
	.ende

;       From "Altirra Hardware Reference Manual".
;	A “Covox” interface is a very simple way to get higher quality digital sound output than is possible through
;	POKEY. It consists solely of a latch to capture data off of the data bus and an digital-analog converter (DAC) to
;	convert it to an audio waveform.
;	Note that Covox interfaces are not standardized, so individual interfaces may differ slightly in implementation.
;	Programming interface
;	The Covox interface is typically assigned an address range such as $D600-D6FF, $D700-D7FF, or $D280-D2FF.
;	Writes to any address in the range change the signal level, which is specified as an unsigned 8-bit sound
;	sample. Reads are not handled, which means that it is not normally possible to detect a Covox interface.
;	The audio sampling rate is determined by the timing of writes from the CPU, which must write to the interface at
;	regular intervals. The sample changes immediately upon a write, so writes that change the sample value must
;	be spaced to reduce jitter.
;	Multi-channel output
;	A Covox interface can be extended to stereo or 4-channel output by including two or four latch+DAC pairs. The
;	A0 or A1-A0 address lines are then used to select the channel. For the four channel case, the channel order is
;	arranged to match the Amiga, so that channels 0+3 route to the left channel and 1+2 route to the right.80

	.enum sound_mode
	covox = 1
	pokey = 2
	.ende

; PCM U8 16khz
sound_block_size  = cart_bank_size
sound_block_start = cart_start
sound_block_end = sound_block_start+sound_block_size

	.if ACTIVE_SOUND_QUALITY = sound_quality.full
sound_file_size = .filesize "../snd/PixelDreamsRedux-Sound-Data-COVOX.bin"
	.else
sound_file_size = .filesize "../snd/PixelDreamsRedux-Sound-Data-COVOX-half.bin"
	.endif

sound_file_blocks = ( sound_file_size + sound_block_size - 1)/sound_block_size
sound_start_bank_number = $10

sample_start = sound_block_start
	.echo "File size ",sound_file_size, " equals ",sound_file_blocks," blocks of ",sound_block_size, " bytes."
