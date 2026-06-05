;	@com.wudsn.ide.lng.mainsourcefile=PixelDreamsRedux.asm

keymap = $600

covox	= $d280

desktop_base = $4000		;2x$400 = $8000 bytes
lyrics_block_buffer = $5000	; 10*10*40 = 4000 bytes
main_sm = $6010	
main_sm_size = 200*40		; 200*40 = 8000 ($1f40) bytes

outro_02_buffer = $3000		; $2000 bytes, to $4fff
outro_02_mask_buffer  = $d800	; $2000 bytes, to $f7ff

.enum cartridge_type
   atarimax_1mb = 42
   megacart_2mb = 64
.ende

.ifndef ACTIVE_CARTRIDGE_TYPE
;	ACTIVE_CARTRIDGE_TYPE = cartridge_type.atarimax_1mb
	ACTIVE_CARTRIDGE_TYPE = cartridge_type.megacart_2mb
.endif

.if ACTIVE_CARTRIDGE_TYPE = cartridge_type.atarimax_1mb
	icl "PixelDreamsRedux-Globals-Type-42.asm"
.elseif ACTIVE_CARTRIDGE_TYPE = cartridge_type.megacart_2mb
	icl "PixelDreamsRedux-Globals-Type-64.asm"
.else
	.error "Unsupported cartridge type ",ACTIVE_CARTRIDGE_TYPE
.endif

?cart_bank_number = 0

	.macro m_start_first_bank

	opt h-
	
.def ?cart_bank_number = 0
	opt f-
	org cart_start
	opt f+
	.echo "Starting bank ", ?cart_bank_number," at ",*,"."

	.endm	

	.macro m_pad_current_bank
	.if *<cart_end
		.if *=cart_start
			.echo "Bank ", ?cart_bank_number ," is empty. "
		.else
			.echo "Padding ",(cart_end-*)," bytes at the end of bank ", ?cart_bank_number ," with ", :1, ". "
		.endif
		.rept cart_end-*
		.byte :1
		.endr
		.echo "Bank ",?cart_bank_number," ends at ",*-1,"."
	.else
		.echo "Bank ",?cart_bank_number," ends at ",*-1,". No padding required."
	.endif
	opt f-
	org cart_start
	opt f+
	.endm

	.macro m_align_next_bank
	
	m_pad_current_bank :1

	opt f-
	org cart_start
	opt f+

.def ?cart_bank_number++

	.echo "Starting bank ", ?cart_bank_number," at ",*
	.endm
