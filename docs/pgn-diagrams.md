# Diagrams in the game text

The PGN window (the in-app game text) can draw a chess board beside the move
that asks for one. The switch is **Options → Diagram** in the PGN window's
menu; it is off by default.

## What asks for a diagram

Two things in a game mark a position as worth showing:

- the diagram annotation symbol, `D` (PGN `$201`), written on the move whose
  position is to be drawn — Game Review puts it on the move before a mistake
  or blunder;
- a comment that begins with `#`.

With **Diagram** on, each such marker becomes a board in the move text, after
that move's annotation and comment. The board is read-only, follows the main
board's orientation, and is drawn from the same position data as the popup
board (middle-click on a move).

## What the switch does not change

With **Diagram** off, the marker is consumed and the move text is laid out
exactly as it always was: no board, no extra lines. The setting is saved with
the other PGN window options in the options file.

## PGN Viewer

The PGN Viewer window has its own **Diagram** checkbox. It drives the same
renderer, so a move carrying `D` (or a `#` comment, when the viewer's text
contains one) gets the same board there.

## HTML export

HTML export draws its own boards and is not affected by this option.
