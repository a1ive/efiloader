/*
 *  EFILOADER
 *  Copyright (C) 2026  a1ive <https://github.com/a1ive/efiloader>
 *
 *  EFILOADER is free software: you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation, either version 3 of the License, or
 *  (at your option) any later version.
 *
 *  EFILOADER is distributed in the hope that it will be useful,
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *  GNU General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with EFILOADER.  If not, see <http://www.gnu.org/licenses/>.
 */

#pragma once

#include "types.h"

VOID ArchRestoreFirmwareContext(
	const BL_FIRMWARE_PROCESSOR_STATE* State,
	const BL_FIRMWARE_PROCESSOR_STATE* PreviousState);

#if defined(_M_X64)
VOID ArchRestoreFirmwarePageTable(UINT64 Cr3);
#endif

#if defined(_M_ARM64)
UINT32 ArchReadCurrentEl(VOID);
UINT64 ArchReadSctlr(VOID);
UINT64 ArchReadTcr(VOID);
#endif
