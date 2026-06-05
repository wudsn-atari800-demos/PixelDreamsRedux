;	@com.wudsn.ide.lng.mainsourcefile=PixelDreamsRedux.asm

desktop_start_bank_number  = $05
intro_start_bank_number    = $09
pictures_start_bank_number = $0b
lyrics_start_bank_number   = $0d
outro_start_bank_number    = $0e

;+---------------------------------------------------------------------------+
;| Type 64: MegaCart 2 MB cartridge                                          |
;+---------------------------------------------------------------------------+
;
; A bank-switched cartridge that occupies 16 KB of address space between
; $8000 and $BFFF. It is controlled by a byte written to $D500-$D5FF. Bits 0-6
; select one of 128 available banks, bit 7 disables the cartridge.

cart_bank_size = $4000
cart_start = $8000
cart_end = cart_start+cart_bank_size
cart_bank = $d500	;store bank number to activate bank

.macro m_sta_cart_bank
	sta cart_bank
.endm
