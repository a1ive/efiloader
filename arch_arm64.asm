;
;  EFILOADER
;  Copyright (C) 2026  a1ive <https://github.com/a1ive/efiloader>
;
;  EFILOADER is free software: you can redistribute it and/or modify
;  it under the terms of the GNU General Public License as published by
;  the Free Software Foundation, either version 3 of the License, or
;  (at your option) any later version.
;
;  EFILOADER is distributed in the hope that it will be useful,
;  but WITHOUT ANY WARRANTY; without even the implied warranty of
;  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;  GNU General Public License for more details.
;
;  You should have received a copy of the GNU General Public License
;  along with EFILOADER.  If not, see <http://www.gnu.org/licenses/>.
;

	AREA |.text|, CODE, READONLY, ALIGN=4
	EXPORT ArchRestoreFirmwareContext
	EXPORT ArchReadCurrentEl
	EXPORT ArchReadSctlr
	EXPORT ArchReadTcr

; VOID ArchRestoreFirmwareContext(
;     const BL_FIRMWARE_PROCESSOR_STATE* State,
;     const BL_FIRMWARE_PROCESSOR_STATE* PreviousState)
;
; State layout starts at BL_FIRMWARE_DESCRIPTOR_ARM64 + 0x18:
;   +0x00 UINT64 SCTLR
;   +0x08 UINT64 VBAR
;   +0x10 UINT64 Reserved18
;   +0x18 UINT64 Reserved20
;   +0x20 UINT64 TPIDR
;   +0x28 UINT32 CurrentEl
;   +0x30 UINT64 TTBR0
;   +0x38 UINT64 TTBR1
;   +0x40 UINT64 TCR
;   +0x48 UINT64 MAIR
;   +0x50 UINT32 InterruptsEnabled
;
; The caller must run at EL1 and must have checked that both contexts identity
; map this code and agree on SCTLR.M/C/I. Every field is loaded before the
; translation registers change, so the window between the first MSR and the
; TLB invalidation only fetches instructions from this page.

ArchRestoreFirmwareContext PROC
	cbz		x0, RestoreDone

	ldr		x9, [x0, #0x48]			; MAIR
	ldr		x10, [x0, #0x40]		; TCR
	ldr		x11, [x0, #0x30]		; TTBR0
	ldr		x12, [x0, #0x38]		; TTBR1
	ldr		x13, [x0, #0x20]		; TPIDR
	ldr		x14, [x0]				; SCTLR
	ldr		x15, [x0, #0x08]		; VBAR
	ldr		w16, [x0, #0x50]		; InterruptsEnabled

	msr		daifset, #3
	dsb		ish

	msr		MAIR_EL1, x9
	msr		TCR_EL1, x10
	msr		TTBR0_EL1, x11
	msr		TTBR1_EL1, x12
	isb		sy

	dsb		ishst
	mov		x8, #0
	tlbi	VMALLE1, x8
	dsb		ish
	isb		sy

	msr		TPIDR_EL1, x13
	msr		SCTLR_EL1, x14
	isb		sy

	msr		VBAR_EL1, x15
	isb		sy

	cbz		w16, RestoreDone
	msr		daifclr, #2

RestoreDone
	ret
	ENDP

; UINT32 ArchReadCurrentEl(VOID) - returns the exception level number (0-3).
ArchReadCurrentEl PROC
	mrs		x0, CurrentEL
	ubfx	x0, x0, #2, #2
	ret
	ENDP

; UINT64 ArchReadSctlr(VOID) - SCTLR_EL1 of the current context.
ArchReadSctlr PROC
	mrs		x0, SCTLR_EL1
	ret
	ENDP

; UINT64 ArchReadTcr(VOID) - TCR_EL1 of the current context.
ArchReadTcr PROC
	mrs		x0, TCR_EL1
	ret
	ENDP

	END
