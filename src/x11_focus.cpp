/*
 * Copyright (C) 2026 Hugh Whelan
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

/** @file
 * sc_x11HasFocus: whether the X server's input focus is in this program.
 *
 * Tk's own "focus" command cannot tell while a context menu or a menubutton's
 * menu is open: the menu holds the grab, and Tk ignores the focus events of the
 * windows outside a grab, so it keeps reporting the menu after the user has
 * switched to another program. Used by tcl/menu-focus.tcl.
 *
 * The command exists on X11 only.
 */

#include <tcl.h>
#include <tk.h>

#if defined(__unix__) && !defined(__APPLE__)

#include <X11/Xlib.h>

static int x11HasFocus(ClientData, Tcl_Interp* ti, int, const char**) {
	Tk_Window mainWin = Tk_MainWindow(ti);
	if (mainWin == nullptr)
		return TCL_ERROR;

	Display* display = Tk_Display(mainWin);
	Window focus = None;
	int revertTo = 0;
	XGetInputFocus(display, &focus, &revertTo);

	// PointerRoot: the server sends the keys to whatever is under the pointer,
	// so no program can be said to have lost them.
	const bool ours = (focus == PointerRoot) ||
	                  (focus != None && Tk_IdToWindow(display, focus) != nullptr);
	Tcl_SetObjResult(ti, Tcl_NewBooleanObj(ours));
	return TCL_OK;
}

void X11_Focus_Init(Tcl_Interp* ti) {
	Tcl_CreateCommand(ti, "sc_x11HasFocus", x11HasFocus, nullptr, nullptr);
}

#else

void X11_Focus_Init(Tcl_Interp*) {}

#endif
