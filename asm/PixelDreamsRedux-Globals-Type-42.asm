;	@com.wudsn.ide.lng.mainsourcefile=PixelDreamsRedux.asm

desktop_start_bank_number  = $05*2	;*2 because the original banks are 16k banks
intro_start_bank_number    = $09*2
pictures_start_bank_number = $0b*2
lyrics_start_bank_number   = $0d*2
outro_start_bank_number    = $0e*2

;+---------------------------------------------------------------------------+
;| Type 42: Atarimax 1 MB Flash cartridge (old)                              |
;+---------------------------------------------------------------------------+
;
; This bank-switched cartridge occupies 8 KB of address space between $A000
; and $BFFF. The cartridge memory is divided into 128 banks, 8 KB each.
; The seven lowest bits of the address written to $D500-$D57F select the bank
; mapped to $A000-$BFFF, bit 7 disables the cartridge.
;
; Upon power up, bank $7F is selected. There is also another version of the
; Atarimax cartridge that selects bank 0 on power up; see Type 75 for details.

cart_bank_size = $2000
cart_start = $a000
cart_end = cart_start+cart_bank_size
cart_bank = $d500	;+bank number to activate bank

.macro m_sta_cart_bank
	sta cart_bank_lo
cart_bank_lo = *+1
	sta cart_bank
.endm
