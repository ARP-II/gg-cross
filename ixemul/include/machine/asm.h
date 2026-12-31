/*      $NetBSD: asm.h,v 1.4 1994/10/26 02:05:57 cgd Exp $      */

#ifndef _MACHINE_ASM_H_
#define _MACHINE_ASM_H_

#include <m68k/asm.h>

#ifdef amithlon
#define WEAK_ALIAS(alias, target) \
	.weak _C_LABEL(alias); .set _C_LABEL(alias), _C_LABEL(target)
#endif

#endif
