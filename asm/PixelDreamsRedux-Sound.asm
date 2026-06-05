;	@com.wudsn.ide.lng.mainsourcefile=PixelDreamsRedux.asm

	.proc sound

;----------------------------------------------------------------------

	.proc init
	sei
	ldx #[.len irq]-1
copy_irq
	mva irq_ram,x irq,x
	dex
	bpl copy_irq
	
	lda sound_chip_base
	sta irq.sound_chip_base_left
;	sta irq.sound_chip_base_right
	lda sound_chip_base+1
	sta irq.sound_chip_base_left+1
;	sta irq.sound_chip_base_right+1

	mva #sound_start_bank_number irq.bank_number
	mwa #sound_block_start irq.sound_ptr
	
	mva #$40 audctl		; Enable 1.77 MhZ mode for channel 1
	.if ACTIVE_SOUND_QUALITY = sound_quality.full
	lda #107		; 16.388 kHz
	.else.
	lda #215		; 8.194 kHz
	.endif

	sta audf1
	sta stimer		; Start timers
	mva #$01 irqen		; Enable 1st POKEY timer
	cli
	rts
	.endp

;----------------------------------------------------------------------

irq_ram
	.proc irq,irq_zp
	pha
	.if ACTIVE_CARTRIDGE_TYPE = cartridge_type.atarimax_1mb
bank_number = *+1
	sta cart_bank
	.else
bank_number = *+1
	mva #$ff cart_bank
	.endif

sound_ptr = *+1
	lda $ffff
sound_chip_base_left = *+1
	sta $ffff
;sound_chip_base_right = *+1	;Pity there are not enough cycles to also set the right channel.
;	sta $ffff

	inc sound_ptr
	beq next_page

return

	.if ACTIVE_CARTRIDGE_TYPE = cartridge_type.atarimax_1mb
main_bank = *+1
	sta cart_bank
	.else
main_bank = *+1
	mva #$00 cart_bank
	.endif

	mva #$00 irqen
	mva #$01 irqen

	pla
	rti

next_page
	inc sound_ptr+1
	lda sound_ptr+1
	cmp #>sound_block_end
	bne return
	mva #>sound_block_start sound_ptr+1
	inc bank_number
	bpl return
	mva #$00 irqen		; End of song
	pla
	rti

	.endp			; End of irq

	m_info irq

	.endp


