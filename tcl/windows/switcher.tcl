###
### windows/switcher.tcl: part of Scid
### Copyright (C) 2000-2004 Shane Hudson.
### Copyright (C) 2006-2009 Pascal Georges
### Copyright (C) 2008-2011 Alexander Wagner
### Copyright (C) 2013 Fulvio Benini

set icons {
{Unknown}
{
R0lGODlhIAAgAIQQACYjYUooEzUsWUU5T3JAHWlJGFtPS3FgQ4VwPJR3LZ9/
KbKUL7ueK9SvGOrAE/rLAP//////////////////////////////////////
/////////////////////////yH5BAEKABAALAAAAAAgACAAAAX+ICSOZGme
aKquKtE8MMzMtAOzpBvL9Gw/OBFh8YM5erNYkJCYGWgPxsPRqDYcDhwhsJgt
DIuXwvCK0rSK7mwgKCsE0x6LUFB72dLH4tCQrwJXVFUzAgJ5AAN2LApFRgwI
AAJhCYhqKwSNPAsClQwOnAhAKXQ7MTMHAAAHYQ+cBlmjZaVfqWCeCqkIsCd0
DFVYNg2cAqszkABkoiZbCkgJBpEHvsapfDe8dV4IA6kDV1ML3AMIvle8XMac
iAk2DgnqiXYMy+jvqmoPDbWecUglBEwYbLo3ow8ndjH6+CMRIABAdQkWdBEG
AKEpJPMYNgyQCkBDgNwAeMLCY+GIjepLPG7s+JGOggRpJM4osZJlw5AqN+oE
SMdEAJwCUNrUSbThiY6pRiAtyvRoRxJIaTY1EVUEUgAsAlCtCuFqkBJerXL9
2nXsWLJoWYQAADs=
}
  {Temporary database}
  {
  R0lGODlhIAAgAMYaACEhISQkJC0tLTExMTU1NTk5OTo6Oj09PT4+PkJCQkND
  Q0REREZGRklJSUtLS0xMTE1NTU5OTlFRUVJSUlNTU1RUVFVVVVdXV1hYWFlZ
  WVpaWltbW1xcXF5eXl9fX2BgYGFhYWJiYmNjY2RkZGVlZWhoaGlpaWpqamtr
  a2xsbG1tbW5ubm9vb3BwcHJycnNzc3R0dHV1dXZ2dnd3d3h4eHl5eXp6ent7
  e3x8fH19fX5+fn9/f4GBgYKCgoODg4SEhIWFhYaGhoeHh4iIiImJiYqKiouL
  i4yMjI2NjY6OjpGRkZKSkpOTk5SUlJaWlpeXl5iYmJmZmZqamp2dnaKioqam
  pqmpqaqqqre3t7m5ubq6uru7u729vVpaWlpaWlpaWlpaWlpaWlpaWlpaWlpa
  WlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpa
  WlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWlpaWiH5BAEKAH8A
  LAAAAAAgACAAAAf+gH+Cg4SFhoeIiYqLhVtZVlhYjJOCV1VTUlmJT4JJg02K
  XFpUjok2Nzc1pzZHilFQSlFUiky1tVGIPSq7vLsuiENLQkdHUog5GMnKySeI
  KEMnNTVBiRIP19gPrYcjIUQhITyJMgnl5hOJKjU7Ly9DihAE8gQGSIkULxbg
  MYo0HP8cSiSK0sCBiwYNVihqkaFhBg+JiGjIwKKhQkQ4HCjYuHHEoSYaOSpg
  cNFQAgQoUyKAYoiESpWUYsqcSbOmTZtJfkzioUMnoxsuXOhgFBQGIx8lSvBj
  JMTEu0UdNnQQ5EEcrUkVJFTg4UGCjURAVIhYYTXRhwVoFzgANS5FDkZDRgzI
  NQBi0QEDESY5YMB3iaImAgQMKMKoBovDi4JcWFz2UBQLBSIXWAAE0QzJkV8k
  EgCgs2cATgw5+dw5wLabqFEHAgA7
  }
  {Clipbase}
{
R0lGODlhIAAgAOekAGBBE2lGFHBLFnFMFXFMFnJMFXFNFnJNFXJNFnVNFndP
FlxcXF1dXF5eXl9fX2BgXolgH4thH41iH45jH5BlIJJmIJNnIJVoIJdpIJhq
IZprIZxsIZ1tIZ9uIaFvIqJxIqNxIqRyIqZzIqh0I6l1I6t2I39/ca13I654
I4CAfbB5JIGDfrJ7JIGDf7N8JIKEgIKFgLV9JLd+Jbh/JYyGeLqAJYeJhIaK
hIeKhIeKhYqKfbyBJYiKhIiKhYeLhYeLhpCJeb2CJb2CJpGKeb+DJsGEJouO
icKFJoyPipaNeo6Oi8SHJsWHJ42Ri46RjMaIJ5GRjZeXipmZjZiYl5ubjqGh
laOjoKSkmaOjoqSkmqionaqqoKqqoauroKuroqmrqaysoaysoq2toq6uo7a2
rLa2rbe3rbe3rri4rri4r7m5r7m5sLq6sby8s8PDw8TEw8TExMTFxMXFxMXF
xcbGvsbGxcbGxsfHxsjIx8nJwtDQz9DQ0NTU1NXV1dXW1NbW1tjY2Nnb2dzc
297e3uPj4ubm5ejo6Onp6Onp6erq6erq6uvr6uvr6+zs6+zs7O3t7O3t7e7u
7e7u7u/v7u/v7/Dw7/Dw8PHx8fLy8vPz8/T09Pb29vf39/j4+Pn5+Pn5+fr6
+vv7+/39/f7+/v//////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
/////////////////////yH+FUNyZWF0ZWQgd2l0aCBUaGUgR0lNUAAh+QQB
CgD/ACwAAAAAIAAgAAAI/gD/CRxIUOCCgwgPFlzIcOECKVQiUpGyoKFFgg8Q
6jDB0YQOhA8u/lNwgIBJkwyqXFkZpWWUlVeqMBBwkkCBBAQRMHnCk+cCNl3A
CAUjpqiYMW0WBOn5pAgCggR4JulBdUGeNWrSoEFzxkwZMmToLFhBdUiIJwSg
8uxBqq0DLWHCeJnLpe6WLVkcYGrb4wNatU/YVqqEpUHCwwsaTClUiVQPD38H
Rl0ieDAhQJgzawYkKFLjHh0iC4x6pPLg06hTT5rkmIPof1GLmE5Ne/WkSI43
vI5KpDKe38CD3xleJxIkxxp2Pwkym3al1ZGiP3rkOIPyHc1Rr5YUHdIjR40c
/mNQXsO3cOJ15siRM6gRI8cXlM/IDt34dPCMGC1ybEG5jNn1RXKfe/opoohj
FSgXQ2XD2VFHenLA8cYbbrhhYCKIiNIDBcq5wJZt3Q1YoCIYImJIKD1MoBwL
H4b4HYGLkIiIiYYY8kkPEiinAlvRrSdhhRXuMeMhNSLiyI0RKIcCW96B516M
MtJoCCOSXAJKDxAod0IPo7w4Yok1GqIIJJZoYkkgOGSZlmRPlNCDKDBGSaQh
iEByw503IHGDD2qqRUIPoYw4ZJGOUIKJD3388YceTmCp3Ag9eHLhjGFSeYkm
nNygaBxIvODomqM9IUIPm4BZ45hlcgKKJk3w8cUPUy0oYUOfbIbQgyaZYHLJ
rphoskknoIgiih83GAFDClBYMatyIABB1bPQQpsDDjxQZYMNNNAqkAFFMOXt
t+DyJIQBBAUwQE3opquuSQMAINK7IgUEADs=
}
  {PGN format file}
 {
R0lGODlhIAAgAOeiADMzM0tLS0xMTE5OTk9PT1BQUFFRUVJSUlNTU1RUVFVV
VVZWVldXV1hYWFlZWVpaWltbW1xcXH5YHV1dXX9ZH4BaIGBgYIFbIoJdJINe
JWNjY4RfJ2RkZIRgKGZmZoZiK4ZjLGhoaIhlL2pqamtra21tbW9vb41rN3Bw
cI1sOHJyco9uPHNzc5BvPI9wP5FwPpFxP3Z2dnd3d5R0Q5J1R3p6epV2RpZ4
SX19fZh6S5l8TYCAgJp9T4GBgZt+UYODg4SEhJ2BVJ6CVoaGhqCEWYiIiImJ
iYuLi6OIXoyMjKOJX6SKYY6Ojo+Pj6aNZJCQkKeNZZKSkpOTk6qQapaWlpmZ
mZycnLGadp6enrijg7qlhrunibGxscW0mse3nsm6ob6+vr+/v8DAwM2+qMHB
wc7AqcLCws/Bq8PDw8TExMbGxsfHx8jIyNXItd3TxN/Vx9/WyODXydva19va
2Nzc3N/f3+Dg4OHh4eLi4uji2OPj4+Tk5OXl5ebm5ufn5+jo6Ovo5Onp6erq
6u/q4+vr6+zs7PDs5e3t7e7u7vLu6O/v7/Dw8PPw6/Hx8fLy8vPy8PPz8/T0
9PX19ff18vb29vj39Pf39/n39fj4+Pn5+fr59/r6+vv6+Pv7+/z7+vz8/P39
/f7+/v//////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////
/////////////////////yH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGD
CBMqXCjQisOHVqhIaZKkCJAeOGrEUGGCRAgOHBQgtAIKVKhNoUqW/MSyk8tN
MDPJxCTyIEk6onLq3MlTJx6aI0PRkCABg4gyob6suNBihRdROYi+QSLhRk2D
VkLNkdCiEogPYyRc4TQICg9RmooKSfvoakGSdSS8MNRBhA8JiXJ6cpNTQhYJ
cSQAtQkqLtEUbWZI8CQqCFEdoiQwykBEsFuCJO1IgKFzioQ8oiaJwBtZlBai
mB4gHAJKjoQUoXK+kbDkEhwKEtBK0ARog2AHCH+AckG0i84zJyrYcJI7qhJR
WwQ3QLjjE56e2HUWEkUIEwOEOD7+6clOXlShwQZriN9zh5AfMmDAhJk/X4x9
MWgOHcKUAKGMTnvwcUchfwQSiCCEFFKIfog06CAimByAEAsACkggGfTdJwYZ
HJKRhiKKYFIAQih0wkcfeBxyYIIMgrjIizAuYskACJVgIooqIrggIoq82MiP
QMooAEIjbNKHH3ocIogZYdjXoRlQmoGGGo40YkkACHlgJBd8KMkij4s04ggk
kEQSCZmOXImQBkYKkiQhaDhJBpRo1FnnGmeqeZAFmRy5ByJf9ihmmZJQQokk
kkSip0ET9PnHn3A6SWedaVTKRqKLFuRAJn48CuiCgo4ZSaGWYGLJoZkStAAm
nUIaJ4dKk65RqqmoYnkQApj04emXYYpK6qmY2moQAbnuumOPvhZqaLAIGXAq
JZCYasm01FZrrSUGIKTAttwu4O234Ia7AAMAMGTuueieGxAAOw==
}
  {My games}
  {
  R0lGODlhIAAgAOeOACAgICUlJSoqKi4uLjMzMzY2Njg4ODo6Ojw8PD09PT49
  PT8+Pj8/P0BAQEJCQkREREVFRUZGRklISEpKSk1LS05OTk9PT1FRUVVSUlNT
  U1RUVFZWVllVVVhYWFtYWFxaWltbW1xcXF5cXF9cXF1dXWJfX2BgYGFhYWVi
  YmVjY2RkZGhlZWZmZmllZWhoaGtnZ2xoaGxpaWpqam9sbG9vb3Jvb3FxcXVy
  cnR0dHZ2dnl2dnd3d3h4eH13d3p6en55eXt7e4B6enx8fIB8fIN9fX9/f4CA
  gIR/f4GBgYKCgomDg4WFhYaGhoqFhYyGhoqKiouLi5CQkJWOjpaOjpGRkZKS
  kpeQkJSUlJWVlZuUlJ6Wlp6Xl5qampycnKKamp2dnaKbm56enqScnKCgoKef
  n6KioqmgoKqhoaWlpa2kpKioqLCmpqurq6ysrLGxsbKysrOzs7S0tLyysra2
  tr6zs7+1tbq6usO4uLy8vMO5ub29vcW7u8e8vMDAwMi9vcfHx8nJyczMzM7O
  zs/Pz9LS0tTU1NbW1tra2t3d3eLi4uTk5Ojo6Orq6uzs7P//////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  /////////////////////yH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGD
  CBMqXMiwocOHECMqtEOxokU7Ev+p+cKxo8eObSLC0YMHz5iTbkrGOVlGop1G
  MHnI7ANzkEweSSLOYcQTh089PAP5xHElitGjSJFyEfhmkVMaUO04BQSVxpMu
  WLNq1YpGIBMfYA2J7QKWilhDPGSoXcuWrRGBQljIVUQXi9wldBXlkMu3r18c
  AnmcGJyoMJXBSAonsjG4sePHNARCCUO5suXKKkJo3syZswyBYxCJ7kCajZ/T
  TUh3SHHaj44OrWOfFtjlkO0MuNW0JoM7w5DWNzKcFiOlePEsAqv8WW6i+ZjT
  e/JcqFBhS53TNSpgp86dhEATE8L9ny1yGoyfGOHpiDk9YwL78PA7CAQBoX6h
  +0BOE/HjBIIIP0ecBgMEAtZnoAYCbdDAgoQ0uMNpLcixRgM/+PHBaSs0cJoW
  TnTYoQUCAdHGiM2BdxoKU/ghgRd0JHAiArK1NoFXgtRowI0GnFbCC368cIcV
  OfpRQpBD4mhABAIlEciSBDRJwGkjLMCHGX7A8KQfI1yZpZMEOCCQC0cNIOYA
  p3kwwBmnKUCmH2aWOaaYCQjEgAB01inAaRwI0IMfadCJ551+WEHEoIMqIdAB
  ASSqaACnYRAABX4EkWijjMY42z8TAKDpppx26umnBQz0gIGklmrqqfVlpOqq
  rEIUEAA7
  }
  {Large database}
  {
  R0lGODdhIAAgAKEAAP8AAP///wAA/wAAACwAAAAAIAAgAAACiYSPqcvtH6KctFpks544iA9+
  WRhGHQmOqGAeUblR8AnH3uzeNxunYkB7/VS8X1DIq6SELQNTspxEdcCcZTqldIjIzZaYrXzB
  tvE1LLaChxmz9IeWuLtQtjbHDmN5xx33eRRHZ4THIlhnyFd4+LZEY9fjuEiyJum0Q3mG0gRg
  4ymn9un1QFpqeloAADs=
  }
  {Correspondence chess}
  {
  R0lGODdhIAAgANMAAAAAAAAAqgCqAACqqqoAAKoAqqpVAKqqqlVVVVVV/1X/VVX///9VVf9V
  ////Vf///ywAAAAAIAAgAAAEuPDJ+YC1NOs97fkfxo0UcDxgKpIcgL5p6LLZPJ24atM7leu8
  1waHAo5MMM4PtKoliRniwTPdmFLJ4ZWpuVI/2U6sWgsxvk/UltrzMs5f6TpEFk/fF/RpLivf
  zzJUaipqbTKATBd0XFNta1uJi5E9EnFjTJd1XZCXnFwkliqZlJueU52kNQYGlpxNoKusX480
  JbEeuI21qqsmvhe7Xbe/wS23p6nBAMO6xcK9yM7Pss3SGdAuydKvNBEAOw==
  }
  {Computer chess}
  {
  R0lGODlhIAAgAOezABVBgRtFhRFKiSBHiBNLihVMjCVMhzpmokNpmj9qpzhuqkFsqUxrl0FupE1s
  mEpspDpwrERurE5tmTtxrUNwpj1yrkRxp0VyqD90sEt3rkV5tUx4r055sVB7s1F8tFJ9tVN+tlV/
  t0yCuHx6flt/slaAuX17f1yAs1eBuk+Eu12BtFiCu1CFvFaEtVyDsF6CtVmDvFGGvV2EsV+DtlqE
  vVKHvoF/g2CEt1uFvlOIv1mHuGaEsmGFuFSJwIOBhVqIuVuJulaKwWOHulyKvF2LvViMw1mNxF+M
  vmWLuGCNv2GOwGeNulyQyGKPwWOQwmmPvGSRw2qQvWWSxGaTxWyTwGeUxm2UwWiVx26VwmmWyZKQ
  lG+Ww2qXyo6SlZORlXWWvnCXxGyYy5SSlnaXv3GYxW2ZzHeYwHKZxpaUmHOax3mZwpeVmWeez3Sb
  yJKXmXqaw3Ccz5iWmnubxJmXm3edynydxX6fx56coIChyZ+doaGeoqKfo6Wip6ekqamnq7K0sbO1
  srS2s7a4tby+u72/vL7BvcDCvsHDv8XHxLvK3rzL38jKx73M4MnLyMrMycvOys3Py87QzM/RztLU
  0dPV0tTW09XX1MzY5tLY2tbY1c7a6NXa3Nja1s/b6tbb3dnb19rc2dvd2tne4d3f3N7g3eDi39rj
  6+Hk4OPl4eTm4+Xn5Obo5efp5ujq5+nr6PL08fn7+Pr8+f7//P//////////////////////////
  ////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////
  /////////////////////////////////////////////////////yH+EUNyZWF0ZWQgd2l0aCBH
  SU1QACH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGDCBMqXDjQi5iHECNKlNhFYSNZGDNq3LgR
  kkJHlwAMECCAAIECBQyoXLkyAKNIHzVZeHFDCJIlUaiAGTMGzJctQLfISAQzoSNND0io4AEEp5Ut
  ZM6oIQMGKBYXRGM2IFEzyRMqW8CkkUP2jZozZHZkNaqJQosfQJREwSL2jRw7dtpsiQJkw1qERynM
  AJIEihUwZ9rQwQNmRYcNGCocUFQUsKYIN4A0kYKFjOI0OT6I7qAhQwLKMS/8OOLkcJo2TXrkqMEC
  xQcPHBagZquadZUsUo4YUZKkSBAcLEp4gLDbMoQUNXoQbgJlyhQpTZIEyZEiBPPKB4/+KhABo8eR
  JlOyhFlfxYmRHskvNA+vSUEJFkGUMKkShg2cMldAoUQQNKBQwV/hmYKABA40yMCDED7YYIMIdAKe
  QY7IEsuGHHboIYeyeJTQIY2UaKIjKKaoYoqPIKKQKJHEGCMkNNL4yI2OmLjIIo14kpAenPwByJCA
  BGLkkUgi+QcndxxkgiiDJCnllEYOwskIBsUByypcouLlKad88gknZHJCyplokjLKK2sYtIkrrHC5
  ipeonFKIIHgKQgiYfPKJCiYFudEKnX2eMoohhxiC6CGkFMonK2gQFMcnMlYa4ySUZErJJJZW+kkc
  BM0xSiWklkoqJXpooaoWe1hiqqkio8xBkA98+GHrrbj2oWsfuPbqBx82MCTssMQWa+yxyBoUEAA7
  }
  {Sorted Index of games}
  {
  R0lGODdhIAAgANMAAAAAAAAAqgCqAACqqqoAAKoAqqpVAKqqqlVVVVVV/1X/VVX///9VVf9V
  ////Vf///ywAAAAAIAAgAAAEovDJSau9OOvNu/9gKALkE5wPqa5A10pJHGtvxrImqkrAcWC1
  i2zGS/kut1wglUwZf5UgbIh09qCT0ml5w1mflNcwsWmZwbyuuvQ1H52hs/z9WkvbVvoIfy0y
  11F8enFtCQGDgBZyKYeDIHKGPo4fco1vW5iZmDVmkZI8Y6FjAEtWllh2ajqebxSir2OnGJq0
  mpJYF7e6u7scvL+3IsLDxMUUEQA7
  }
  {Player collection}
  {
  R0lGODlhIAAgAOfIAABO/gBQ/AJU8QBU/gNV8QBW/QBb/gFb/gBc/QBg/gBh
  /Qxe7wFh/gBl/gFm/gBn/QBr/gBs/RRk9gNt/hJo9wBy/gBz/gB3/gB4/gB9
  /gt4/gB+/gJ+/gCC/gt9/gCD/gCJ/gCK/gGK/hKD+wCP/g6J/gGQ/hKI/CV/
  /gWR/gCU/jV97wGV/jZ8/hCQ/gCZ/hyL/h2L/gGa/i6F/g+V/huP/hCV/i+G
  /hyQ/gCg/iSP/gGh/gud/gai/iSV/B2b/gCr/gGr/iea/hCm/gCw/ham/gGx
  /kiQ+A+v/hCv/hCw/jad/iml/i+i/huu/hSy/RC1/RC1/kiZ/liR/gq6/lmS
  /gu7/kid/iO0/hW9/Ra+/jqs/l2d9Ce3/k6k/lyf9Su3+iy4+T6u/jmx/i65
  +Se8/j2x/lyj9ju1/lym9yXC/lyp+Hmh3GWl/ki1/lys+XCk/lyw+mWs+km6
  /nCn/lW2/lyz+zbH/TfH/TjI/V22/DDN/l25/Wq1/kbI/E/E/kjI/F69/V/A
  /lvE/lzE/my8/lvF/lzF/mDD/nC7/kvQ/WHG/oG3+XK+/UvS/W/A/oG5+VfQ
  /WPK/oe4/lvP/FnQ/oC9/om5/lrS/XfE/lzS/X3G/n7G/nvI/nDP/pC//nDR
  /m3T/pDC/oPK/n7S7m/b/pXJ/nvY/JrK/pvK/pDR/o3T/pvM/p3M/oTc/p/S
  /oze/rbO/qfW/qnW/qLa/rbQ/rjP/q3W/rjR/qfa/rbU/rjU/rbW/rjW/rba
  /rjb/rDg/q3i/rLg/rbf/q3k/rjg/rjm/rjn/q6urq6urq6urq6urq6urq6u
  rq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6u
  rq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6u
  rq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6urq6u
  rq6urq6urq6urq6urq6uriH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGD
  CBMqXMiwocOHECMmJIUpksWLGDVJ/KcIz52PIEPmcSSxVLFilaxQUeMKFiwt
  VKzskXjnJCgjRMoQO3YsChEiWfwAGkq06FBKBGsW8xQESJdgxowpAQIECpgw
  WLNqxUrm1MA/gwgNOkSWkFlDZLEgScK2rVu2T0INdNKjxxxgwlYNqUtLmDA0
  OQILHix4h6SBRV68cDOsmCoeinOdNKO4smXLMhYNHLNlS51NnB6J6ZyJEycm
  KlKrXq2aBaKBnWTNKmSDRpNXs2b9oEEjBYnfwIMDNyFo4ChfvxKJACHk1q9f
  LkBIn069OogQgQY2YtWqD44aS0zPtWpVooP58+jTd/jAZ6APGDG8oEplSUeM
  GBwy6N/Pv3+GDXoMdMIFF1zBSy+ieEDgggw22CAGdgw0QgUVSKHLLp9oQOGG
  HHbYoQVxDCTHJJe0ccMMKEwAwYostuhiixG8MRAkteBChwMN5Kjjjjz22MAD
  awzESCy2wMFAAkgmqeSSTCagQBoDHTFFFS0cYMCVWGap5ZYGIHDGQBQMIOaY
  ZJZpZpkFfDGQBAC06eabcMYJZwBcDLQCAQLkqeeefPa55wJsbCTooIQWauih
  BwUEADs=
  }
  {Tournament: All-play-all}
  {
  R0lGODdhIAAgAKEAAP///wAAAAAA//8AACwAAAAAIAAgAAACZoSPqcvtH6KMYM6HM7RVdq+F
  4kg2gnEC6YqW7usIsmwExnDnAL7rmA1rAF0zWq+i4yl9mmFQ4QwVU0vkscojRZ+HbayY1AGx
  QS/XnJiGr7X1E13+ztZka5ZrxSO8ara/CqcnOJhQAAA7
  }
  {Tournament: Swiss}
  {
  R0lGODdhIAAgAIAAAP8AAP///ywAAAAAIAAgAAACRYSPqcvtD6OctFoQss437d0hnxYeI1di
  Z6qO7BlU8Pw59B03OG3vcO9z6YJCBrG4ONYov1Sz9AxFO9NL1XJlabfcrldRAAA7
  }
  {Grandmaster games}
  {
  R0lGODlhIAAgAOevACAgICUlJSoqKi4uLjEwMDMzMzY2Njg4ODo6Ojw8PD09
  PT49PT8+Pj8/P0BAQEREREZEREVFRUlHR0lISEpKSk1KSk1LS0xMTE5OTlFR
  UVVSUlNTU1ZWVllVVVhYWFtYWFxaWltbW1xcXF1cXF5cXF9cXF5dXWJfX2Bg
  YGFhYWViYmVjY2RkZGZmZmllZWplZWhoaGtnZ2xoaGxpaWpqam1qam9ra3Ft
  bW9vb3FxcXR0dHhzc3Z2dnd3d3p2dnh4eH13d3x4eHp6en15eX55eXt7e4B6
  enx8fIB8fIN9fX9/f4CAgIR/f4GBgYZ/f4KCgomCgomDg4WFhYaGhoqFhYyG
  ho6Hh4qKio+IiIuLi5CJiZCLi5KMjJCQkJaOjpGRkZKSkpeQkJeRkZSUlJWV
  lZqTk5uUlJ6Xl5qampycnKGamqKamp2dnaKbm6Sbm56enqScnKWdnaCgoKef
  n6KioqmgoKqhoaWlpayjo62kpKioqK+lpbCmpqurq6ysrLOpqbOqqrasrLet
  rbeurrGxsbKysrmvr7Ozs7S0tLyysra2tr2zs76zs7+1tbq6usK4uMO4uLy8
  vMO5ucS5ub68vL29vcS6usW6usW7u8a7u8e8vMDAwMe9vci9vcfExMfHx8nJ
  yczMzM7OztLNzc/Pz9LS0tTU1NbW1tra2t3d3eLi4uTk5Ojo6Orq6uzs7P//
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  /////////////////////yH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGD
  CBMqXMiwocOHECMqdESxokVHEv/pYcOxo8eOfiIeqhQpkpyThEoiOklHoiNX
  MH/I3ASTlMwfTyIqasVTh89KPEP51DGmi9GjSJGiEViIlVMcUB05BQUVx5U0
  WLNq1XpH4BQhYE+JTQP2i9hTP2ioXcuW7RKBR1rIXUWXjFwpdFfxkMu3r18d
  An+kGKyq8JfBTQqryjG4sePHOARmeUO5suXKLERo3syZMw2BclKJ9kC6j2hK
  ahJhkgRoiwnSnWJTIe1hRexO/9Kg2r2htx5UozR1wiMmTqZOg0ZsuD2n9wYk
  t/+B+UQdhXU5njh18oGhe43jXDD+xF4kKUP3M41i/0NBof1ZJWU6wWlPf8iN
  CxRit+k0oz0jOOqFEMGAphRYhCCdBDHgggzGlkQnVURAQidMqMeBAxiWomEP
  k3QSA4YghhibC4nw4QARnYCgXhF+tGgde5B04kICNN4WWwKxqeBFJxOswYgC
  6k0hypAHFHnAH53sYGQUUZgR2wGxnRCDh5CEASVuT4SiZQFcFmBFJ250yWUJ
  sRUQWwkMaFJHJzKYiRsMRw0g5wASXNKJDXMS8GAnA8T2wQB2xLZAn7g1IMCh
  iB76gnBwOKGFIbF5IUBsHQgARCd5HKoeAgF06qmnEGARiCWP7AFFBZ3GpkEA
  FnRiRKoduFEAwKy01mrrrbgaMNADDPbq66+9ZiTssMRCFBAAOw==
  }
  {International Master games}
  {
  R0lGODlhIAAgAOeNACAgICUlJSoqKi4uLjMzMzQ0NDY2Njg4ODo6Ojw8PD09
  PT49PT8+Pj8/P0BAQEJCQkREREVFRUZGRklISEpKSk1LS05OTk9PT1FRUVVS
  UlNTU1RUVFZWVllVVVhYWFtYWFxaWltbW1xcXF5cXF9cXF1dXWJfX2BgYGFh
  YWViYmVjY2RkZGhlZWZmZmllZWhoaGtnZ2xoaGxpaWpqam9sbG9vb3Jvb3Fx
  cXVycnR0dHZ2dnl2dnd3d3h4eH13d3p6en55eXt7e4B6enx8fIB8fIN9fX9/
  f4CAgIR/f4GBgYKCgoWFhYaGhoqFhYyGhoqKiouLi5CQkJaOjpGRkZKSkpeQ
  kJSUlJWVlZ6Xl5qampycnKKamp2dnaKbm56enqScnKCgoKefn6KioqmgoKqh
  oaWlpa2kpKioqKmpqbCmpqurq6ysrLGxsbKysrOzs7S0tLyysra2tr2zs76z
  s7i4uL+1tbq6usO4uLy8vMO5ub29vce8vMDAwMi9vcfHx8nJyczMzM7Ozs/P
  z9LS0tTU1NbW1tra2t3d3eLi4uTk5Ojo6Orq6uzs7P//////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  /////////////////////yH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGD
  CBMqXMiwocOHECMqtEOxokU7Ev+d4cKxo8eOayK60YMHD5iTbEq+OSlGoh1G
  MHvI5ANTkMweSiLGWcQzh089PAH5zGElitGjSJFmEdhGkdMaUO04/QO1xhMt
  WLNq1VpGIJMfYAuJ1QJ2ithCPWaoXcuW7RGBQ1rITUT3itwldBPpkMu3r98c
  AnugGIyo8JTBSQojujG4sePHNQRC8UK5suXKK0Ro3syZ8wyBYA6J9kBajWg8
  Hvr02ZFadRPSHlSoXu2hhUAthnJr2H0mNx0NqnEAVx1mtwYis4WjEEjFj/MT
  0ME4R2NBtY3qfeTkwWDBApY61i3+lBB4goL5s0bMm1dNg4LqLn1kmJ/zhT0F
  DwJDRNhPqH+Q/fupFkMEqhXRhxMRjNAHEgJGsIFAHDgg4SAU8iChhKqx4IBq
  LsCRhgNA9AFChg5cIFAQa6QIXXkJtJiAaim82EcKUvQxwRZzKABjAhR4FciP
  BwQpZJCqmXBAkTD0AcMdVRzZh5ESCKQEIFQSYOWVVqpGAgFaMrDHGH3EwGUf
  Wz4g0AtHDaDmmmqq9sEAbg5AhmoLwNnHmwoI1IAAfPbppwCqdQBoH4L60IcZ
  fAYqwAECIRDAo5BGGoBqGUzaR6UV9CHEo5QGUIBAFAAg6qiklmrqqQYMBAGA
  rLbq6qsJ+2Uk66y0QhQQADs=
  }
  {Blitz (fast) games}
  {
  R0lGODlhIAAgAOfxACEhISUlJSoqKisqKS4uLjQyLDMzMzQ0NDY2Njg4ODk5OTs7O0I8Hjw8Ozw8
  PD8+Oj4+Pj8/P0FBQUdCLEJCQk5FG0REREhGPUZGRkdHR0pKSk1LQktLS09PT1BQUFpSK1RUVFtV
  O2FXKFdXV1pYT1hYV1hYWFlZWVxcXGNdQl1dXWBgYGNhWHNjFmFhYWJiYmljRXBmM2VlZWZmZmlp
  aX1sGmtra3ptL3NuWW9vb3BwcIRzHnJycnR0dIB2R3x2WHZ2dnh4eHl5eXp6epJ+HIp9P3x8fH19
  fX9/f5uDDoKBfIKCgpaFMIODg4aGhoeHh6CLJoqKiqmOCqeOE4yMjJCQkJGRkZKSkpOTk7CXGreZ
  B5WVlbqdEb+fAr6gCcOhBZ2dnb+hFL6hF56enp+fn8OkDKCgoMWlA8elAaGhoaKiosunAMioBMup
  AsypAsupBsypBsuqBc2qAs6qAMyrAqampsysBM6rC9CsANGsANGtANKtAM6uCKmpqaqqqtCvCtSx
  BKysrNOyBdSxD9GzBdW0DtW0G7Kyste6A9m4E7S0tNm5Gtm5Idq8AbW1tdq6Jre3t7i4uNq8Lbm5
  udu9Lt7BCrq6utzAG7u7u9vBJtrAOLy8vL29vb6+vsDAwMHBwcPDw+PLKODIU+nPEsjIyOzTCMrK
  ys3NzezVLe/YDe3VNO/YFM/Pz/DZEPDYHNDQ0PLbFvLbF9PT0/PdG/PdHPTdHdbW1vLeP9fX1/Xg
  KPXgLNjY2OvcgvThP/biMffiNfXiPffkOPXjSfbjSPbjSdzc3PPjV97e3vjnTPXmZ/noTPnoTvfn
  XuLi4vrpXPrqYOTk5Pjqc/vrYfTolPvrYvvraPrscPnsfPrtdPntfvvucejo6PzucvfsmvzvdPnu
  kf7wfuvr6/3xhPrwnP3yi+3t7f3ymPjyxPv0sP32tv33wP351P/60f364P/84v797v/+8///////
  /////////////////////////////////////////////////////yH+EUNyZWF0ZWQgd2l0aCBH
  SU1QACH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGDCBMqXMiwocOHCj95mkixoidQEAUeGsOx
  o8eOkTJO6sSJk5mTh0o6OqkGU0ZM5WIKmfkp5quZQtJkhBSuZ4+fnXqe+tlji5WjSJMmrSNQ0ban
  OaJiemoqao4oYLJq3bqV6b8nQ8LiGgsmrJWxuILYWGvjxyBKkh4xWpQIUBglAo/M2Aut75a9TvpC
  A7J3r5hz8NyxS/fN2B8cPQQGeUG5meUrlJdYbsaD8osiot6REwfOWrJCPl7oEEiFjGuPrzvKUKGC
  xZ125rxx0xbtEhPaNgSmOUbchPFAxDcZX24CCi91z6hJwxYqSwnjMwSCKcYdhPc+3C3+eR8Pw9A6
  Z8qWVVNVhsT4FwKxkJq/on6a+X466NfPZVq2X8Egc0scKezXgQoCraDBgrs0iMSCEC54gybo6JKL
  L70IMoccbrTxRQwnCIQCBiTaYqIRJKaIwQZvdDPONcwAk8swxAiTiRchYACCQCNI4KMsQAbh45AS
  ELGHHnnggcostNTiCh9TXOCjBwIZEciVLmSpgQNcdtnlA3CsAksso7CxQwNdciCQE6y0mcCbcMYJ
  5wd2pNJKJWeIIGcGAjVxyp8GBCrooILWgEgphGgxAaEGUCAQDVVESsCklFZKqRSN0JFEAZZOCoFA
  EQgg6qikljoAGmu0UCqpCgi0QAAtsMYq66wMdFHBrLMeIJAFAPTq66/ABissAgOhQNuxyCar7LIZ
  Nevss9BG21BAADs=
  }
  {Tactics}
  {
  R0lGODlhIAAgAOeKACAgICUlJSoqKi4uLjMzMzQ0NDY2Njg4ODo6Ojw8PD09
  PT8/P0A/P0BAQEJCQkREREZEREVFRUZGRkpKSkxLS05OTk9PT1VSUlNTU1RU
  VFZWVllVVVhYWF1aWltbW1xcXF1dXV9eXmBfX2JfX2BgYGFhYWNhYWRiYmVi
  YmVjY2RkZGhlZWZmZmllZWhnZ2hoaGtnZ2toaGxoaGpqam1qam9ra29sbHJt
  bW9vb3Jvb3Rvb3FxcXZxcXVycnR0dHdzc3Z2dnl2dnd3d3h4eH14eHp6ent7
  e3x8fH9/f4CAgIGBgYKCgoWFhYaGhoqKiouLi5KMjJCQkJGRkZKSkpiSkpSU
  lJmTk5WVlZqampycnJ2dnaObm56enqCgoKKioqWlpayjo6ykpKioqK+mpqmp
  qaurq7KpqaysrLGxsbKysrOzs7S0tLuxsbyzs7a2tri4uL+1tcG2trq6ury8
  vMO5ub29vcS6usa7u8e8vMDAwMi9vcfHx8nJyczMzM7Ozs/Pz9LS0tTU1NbW
  1tra2t3d3eLi4uTk5Ojo6Orq6uzs7P//////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////
  /////////////////////yH5BAEKAP8ALAAAAAAgACAAAAj+AP8JHEiwoMGD
  CBMqXMiwocOHECMqlEOxokU5Ev+J0cKxo8eOZyKqqTNnTpeTaEquOelFopxE
  MIfIzAPzj8whSyK6QcTTh886PPv49FElitGjSJFiEZjmkFMcUOU45QMVh5Ms
  WLNq1fpFYJMiYAWJzQJWilhBQ2aoXcuWbRKBR1jINUT3ilwmdA0Bkcu3r18f
  AoeUGFyosJTBSgoX2jG4sePHOAQ+4UK5suXKKj5o3syZ8wyBXQiJ5kC6jOg5
  pFPr0ROEg4stcO6woRKCNAuBWQbpxsBbjO43vIOv7iECjp4xVtroCcO7hMAp
  e6KTmN4lOpkK2LGvzgFFDxjsJ1bYp6gAQiCJCejPIkHPnv1qGzWImEBfYXWM
  CRwEeojAP5B/I/wFGOBqMggYwQ96xEFBBBkIpEEDEAIioRAQVljhaitYSAMd
  dsAAoQUCGXHGiNOdl8CJKJ64GgootoBHHB2gOIFXftR4wI045njjaiPgaIYe
  POQogUBL9GEkAUgmqSSSOugAQZI36MCAkg4I9MJRA2Sp5ZZcdrmlAgItIMCY
  ZJZp5mobkIlmmQcIhEAAcMYp55yrXRBnnXIWINAEAPTp55+ABiqoAQM9YOCh
  iCYaQUaMNuooRAEBADs=
  }
  {Endgames}
  {
  R0lGODdhIAAgAKEAAP///wAAAP/73wAAACwAAAAAIAAgAAAChYSPqcsZDWOYsa5ns5lYXwoE
  AsZ54TQ+orqCFToK6RynVsulONpBO6/L9Ro/Hkd4Kx6FQ2JLBpUZPbBltfmyWjeg0ql3jAY3
  wTJYuySLxec1tIs+OuJD0RpLRZsUdvbe4Yan0RclmEH49oeAKKV4wDjiyKUlCcNm6EPnMghZ
  iMmn6SXJUAAAOw==
  }
  {Openings for White}
  {
  R0lGODdhIAAgANMAAAAAAAAAqgCqAACqqqoAAKoAqqpVAKqqqlVVVVVV/1X/VVX///9VVf9V
  ////Vf///ywAAAAAIAAgAAAErvDJSau9F+jNu9cYMBxDaZ4oCoRj6rqgJZJvXQLHWs22jec6
  Ca/3+gWCjyExZUQqURLf4XCkPE2UWtPaSmWL0+rkWvrCws6u9yGlpmnQiRbNhWMrYHd9bVbR
  x2plF2d6gHYDGIRiQoGIg0x/jIdLN5FJjZQDW4aZfoWSnSeboKGVn5eTlKOopaaLSRqtmpY/
  H7YetD9Tu7y9vpawv8LCr0IbAcjJysvMSFa30BwSEQA7
  }
  {Openings for Black}
  {
  R0lGODdhIAAgANMAAAAAAAAAqgCqAACqqqoAAKoAqqpVAKqqqlVVVVVV/1X/VVX///9VVf9V
  ////Vf///ywAAAAAIAAgAAAErvDJSau9F+jNu9cYMBxDaZ4oCoRj6rqgJZJvXQLHWs22jec6
  Ca/3+gWCjyExZUQqVaJak/I0caSHw5HaYm6wWmcXqgFvJ1VrtJg9C8enKzvMpcU7c3cSfsPD
  2mJ2fR5/dGh8H2txgHVkfiqMh4JLVpFvk5QDU5KZkIaXnYufe5iUm6ChN5akqaqjX62nSVmJ
  tRyrGlm6u7y9u3pJP77DvcDBGgHJysvMzUhUttExEQA7
  }
  {Openings for either color}
  {
  R0lGODdhIAAgANMAAAAAAAAAqgCqAACqqqoAAKoAqqpVAKqqqlVVVVVV/1X/VVX///9VVf9V
  ////Vf///ywAAAAAIAAgAAAEuvDJSau9F+jNu9cYMBxDaZ4oCoRj6rqgJZKq+JrAsVZzrd2l
  nG4n6Z04wIEwQHwYcZvksvmEJpWHA5NSVUaBU24LiryFJ1UPOLtFj73q17n4/tgkKja1/hlQ
  jnpiNEB/OIFugzeFQYd0iYoPeVp7jy6LWJOCSRaGmYibFZ1tjoQXjJ6kkJyYo05vlqaslFdy
  ja6VtLJcP7mSrUJ2wRy2GlnGx8jJx61OQsrPyczNGgHV1tfY2U27wt07EQA7
  }
  {Theory: 1.c4}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACfYRvoauIzNyBSyYaLMDZcv15
  GDiKFHmaELqqkVvBXCN3UniXebq3/fuLBWlDmwN31CV5S18T+BRqokSqTSCYKB8lwWCQ3Wy1
  PCzZyU15wRdmerX+ZpHvCPY+H7fRZ2h9VvUX2CclaGTI4kc4uKfYWLh4GJkI+cgo5jZZo1EA
  ADs=
  }
  {Theory: 1.d4}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACf4RvoauIzNyBSyYaLMDZcv15
  GDiKFHmaELqqkVvBXCN3UniXebq3/fuLBWlDmwN31CV5S18T+BRqokSq8aEQCKRYJlYwGGyv
  E2VXyy17y2Bxtet8tMNbFlSuzZMva35cPXMHKOhHuGE2mFaoeNjX+Lf4ligZufdoiASHiVip
  UQAAOw==
  }
  {Theory: 1.d4 d5}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACh4RvoauIzNyBSyYaLMDZcv15
  GDiKFHmaELqqkVvBXCN3UggIwlTepa67pHzDoLBFbAF3m57jswzinqPobvpwZocaKneL9Opi
  yZdPMBgIaGWyeM32hrNodRxsftbTa1b+YWUj98fzVThDeJTYZKjohvd4uIglGel4V4l5KQip
  yTiXyRnqZwlQAAA7
  }
  {Theory: QGD: 1.d4 d5 2.c4 e6}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACmYRvoauIzNyB6wgxaZBJm3t1
  FAdo24eJEGmiYelxLQjCo+zRYYvfksn7xYS+l23VQ9JUkWQTYAw6eMvjc5rTWSvOig4jfQyx
  PhIZSURHFRduuikYDFJsuaDRxUNTtrb+DGfXETf3JzZCKBiQWMiStbSoc/LmBlh5CHSFqZlR
  tnnZiWZpGMrJBHpKmjo5yvqpugUbVooa63pQAAA7
  }
  {Theory: Slav: 1.d4 d5 2.c4 c6}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACmIRvoauIzI4QBy5XbTBzJo19
  lkSJUAhoG9CVKvq23hvGcgrWOUbz6u7oBXceU0Q3YnWMF+SJU8IlfckWs+GMyCjCB2grfVLF
  wymqTPZOi9JJc3wUDAaugJyOhb/ZC3ceHTdXdyfwp3ZyJ5iSiAfzdWMns6JnmGF2+PMGqInJ
  aZn2eUQ5uVl5RdppGiZaihrqeep4+aradVAAADs=
  }
  {Theory: 1.d4 Nf6}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACioRvoauIKqJoLrFVrYwhg4tl
  wcZ5IFWNZCeeJiexqdtCZX29q0lXZNxznGTC4MN4GPJAyxyO0YQ+QzPmFFW0Vp1baZfqyXLF
  3iwHe9QWBYPBhJgep8/wJFLTfkfBD3bbXWeh1rdzFfhxhzg0aMcoKNcI+VgWRxlpOcl3qZmJ
  tunZeahkuAeqKAlQAAA7
  }
  {Theory: 1.e4}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACfYRvoauIzNyBSyYaLMDZcv15
  GDiKFHmaELqqkVvBXCN3UniXebq3/fuLBWlDmwN31CV5S18T+BRqokSq8aETCCZKbEowGGw3
  XS5Pa3Z6W2DxhbmOtMNbZLyizdfLb3V6JnVXJXj1F2g4iFjYB0XI0qj4eMg4SQYXWSOZaFAA
  ADs=
  }
  {Theory: Sicilian: 1.e4 c5}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAAChYRvoauIzNyBSyYaLMDZcv15
  GDiKFHmaELqqkVvBXCN30iII8V3yeU7jpYTAoCPk+xkfveNPyXrdnsDo7thkDjXYrbYlBOcm
  WXJKMBgILl6zeM0Gd1todVw6j9TTa2S+QtVXdnf1NVPohmeISLiUyLgxGNnWaPPnWGmFOSm3
  uOnnaRmqUQAAOw==
  }
  {Theory: Sicilian: 1.e4 c5 2.Nf3 d6 3.d4}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACo4RvoauIzNxZQiyZYMOq1i1p
  oENZ4yNiQOedU8p5rSoGtPzRcLiTdY/S6AIfV0bIIbZsSSRPeWlCdDLjCjjBWYbTGI757IYj
  UrJqHEVbS+nKy+kTDAYmg5x+FPugIHfeHDdXB3An8JdGcidoo4hXc/NFiHMFF6Rn+YOIGSVz
  uJbSaPhYRjFnKorlSURXSHn5BuFB6JjqatY6qsaoiFoJy6BVUQAAOw==
  }
  {Theory: Caro-Kann: 1.e4 c6}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACh4RvoauIzI4QBy5XbTBzJo19
  lkSJUAhoG9CVKvq23hvGcgrWOUbz6u7oBYEPYmakQ/qUQ2bReTwlpUtq0/rERiNTLqrqvYaz
  Xo9pvL2wBgOX8axmlXBQeGPdtq/AFwGbTSFE1ncjmHbH97MnFseI6Lg4+CgZeVipB/NGp4XZ
  1UiZWbeJ1olRAAA7
  }
  {Theory: French: 1.e4 e6}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACiIRvoauIzNyB6wgxaZBJm3t1
  FAdo24eJEGmiYelxLQjCo+zRYYvfksn7xYQ+R9A4RBYfSeYy81RFeivqlFjFXpVZ7pbk7Ia/
  0OzLJi5PBYNB6jiuoNRyrZztlta9FXwbA0fXoAPYJHhiB4TI12C1F9eYuAg5echiqBfJWJnJ
  iUbWeRn1+WjJUQAAOw==
  }
  {Theory: Open Games: 1.e4 e5}
  {
  R0lGODdhIAAgAKEAAP/739jGpgAAAP///ywAAAAAIAAgAAACh4RvoauIzNyBSyYaLMDZcv15
  GDiKFHmaELqqkVvBXCN3UngrghDnab7b0Xwtn3DowCUDQZ5t+Us2hazXbcqr9qBFDdf63T5K
  gN2EHKYJBgPBJTr+md/deGvdpoPtETzbrcRXgbWBJoh0OKOFeAbXWPe4Fyk2yahHeWlZ6Jj5
  lLjoWRnaCapRAAA7
  }
}

variable ::windows::switcher::base_types {}

# Initialise icons nicely
set i 0
foreach {icon data} $icons {
  lappend ::windows::switcher::base_types $icon
  image create photo dbt$i -format gif -data $data
  incr i
}

set numBaseTypeIcons [llength $::windows::switcher::base_types]

set temp_dbtype 0

proc getBaseType {baseId} {
  foreach {tagname tagvalue} [sc_base extra $baseId] {
    if {$tagname eq "type"} {
      return $tagvalue
    }
  }
  return 0
}

proc selectBaseType {type} {
  global temp_dbtype
  set w .btypeWin
  if {![winfo exists $w]} { return }
  set temp_dbtype $type
}

# Remember the icon chosen for a PGN file (no header to hold it); saved by Options/Save.
proc ::windows::switcher::rememberPgnType {baseNum type} {
  if {[catch {sc_base filename $baseNum} fname]} { return }
  if {[string tolower [file extension $fname]] ne ".pgn"} { return }
  set ::pgnBaseType([::file::pgnIconKey $fname]) $type
}

# ::windows::switcher::Style
#   The Change Icon tree's row height, written once per theme: at load, from
#   ::configure_style on a theme change, and from changeBaseType for a theme
#   switched another way. Configuring a style while windows are on screen makes
#   ttk invalidate every widget and repaint the app; the call returns at once
#   when this theme has already been written.
proc ::windows::switcher::Style {} {
  set theme ""
  catch { set theme [ttk::style theme use] }
  if {[info exists ::windows::switcher::styled_] && $::windows::switcher::styled_ eq $theme} {
    return
  }
  ttk::style configure btypeWin.Treeview -rowheight 36
  set ::windows::switcher::styled_ $theme
}

proc changeBaseType {baseNum} {
  global temp_dbtype ::windows::switcher::base_types numBaseTypeIcons
  if {![sc_base inUse $baseNum]} { return }
  set temp_dbtype [getBaseType $baseNum]
  if {$temp_dbtype >= $numBaseTypeIcons} { set temp_dbtype 0 }
  set w .btypeWin
  win::createDialog $w
  wm title $w "scidCommunity: $::tr(ChangeIcon)"

  catch { ::windows::switcher::Style }
  ttk::treeview $w.t -columns {} -show tree -selectmode browse \
        -yscrollcommand "$w.yscroll set" -style btypeWin.Treeview
  bind $w.t <<TreeviewSelect>> "selectBaseType \[$w.t selection\]"
  $w.t configure -height 9

  ttk::scrollbar $w.yscroll -command "$w.t yview" -takefocus 0
  pack [ttk::frame $w.b] -side bottom -anchor e
  pack $w.yscroll -side right -fill y
  pack $w.t -side left -fill both -expand yes

  dialogbutton $w.b.set -text "OK" -command \
    "catch {sc_base extra $baseNum type \$temp_dbtype}; ::windows::switcher::rememberPgnType $baseNum \$temp_dbtype; ::windows::switcher::Refresh; ::maint::Refresh;
     focus .; destroy $w"

  dialogbutton $w.b.cancel -text $::tr(Cancel) -command "focus .; destroy $w"
  packdlgbuttons $w.b.cancel $w.b.set

  set numtypes [llength $base_types]
  for {set i  0} {$i < $numtypes} {incr i} {
      $w.t insert {} end -id $i -image dbt$i -text " [lindex $base_types $i]"
  }

  bind $w <Up> {
    if {$temp_dbtype != 0} { selectBaseType [expr $temp_dbtype - 1] }
    break
  }

  bind $w <Down> {
    if {$temp_dbtype < [expr [llength $::windows::switcher::base_types] - 1]} {
      selectBaseType [expr $temp_dbtype + 1]
    }
    break
  }

  bind $w <Home> { selectBaseType 0 }
  bind $w <End> { selectBaseType [expr [llength $::windows::switcher::base_types] - 1] }
  bind $w <Escape> "$w.b.cancel invoke"
  bind $w <Return> "$w.b.set invoke"

  focus $w.t
  grab $w
  update
  selectBaseType $temp_dbtype
}



# ::windows::switcher::Tile id
#   The tile record for an id, or "" when the id is stale.
proc ::windows::switcher::Tile {id} {
  foreach t $::windows::switcher::tiles {
    if {[dict get $t id] == $id} { return $t }
  }
  return ""
}

proc ::windows::switcher::pressMouseEvent {i {w .baseWin}} {
  if {! [winfo exists $w]} {return}
  set t [::windows::switcher::Tile $i]
  if {$t eq "" || [dict get $t kind] ne "open"} { return }
  foreach win {"" .img .body .body.name .body.meta .mark} {
    $w.c.f$i$win configure -cursor exchange
  }
}

proc ::windows::switcher::releaseMouseEvent {fromBase x y {w .baseWin}} {
  if {! [winfo exists $w]} {return}
  foreach win {"" .img .body .body.name .body.meta .mark} {
    $w.c.f$fromBase$win configure -cursor {}
  }
  set dropPoint [winfo containing $x $y]
  if {! [string match "$w.c.f*" $dropPoint]} {return}
  # The tile's number is a database handle, which is 10 or more once the pool
  # has grown; "\d+" would collect the digits of every part of the widget path
  # as a list ("1 2") and copy the games to no database at all.
  if {![regexp {\.f([0-9]+)(\.|$)} $dropPoint -> toBase]} {return}

  set fromTile [::windows::switcher::Tile $fromBase]
  set toTile [::windows::switcher::Tile $toBase]
  if {$fromTile eq "" || $toTile eq ""} { return }

  # A closed card is not a copy target, and a drag that ends on one is not a
  # click on it: only a press and release on the same card opens it, so dragging
  # an open database's card over a closed one does not open it under the pointer.
  if {[dict get $toTile kind] ne "open"} {
    if {$fromBase == $toBase} { ::windows::switcher::OpenTile $toBase }
    return
  }
  if {$fromBase == $toBase} {
    set base [dict get $fromTile base]
    ::file::SwitchToBase $base
    # Every open database keeps the game it last had on the board, so a click
    # that comes back to one resumes that game instead of replacing it with the
    # first. Game 1 is only the landing place of a database with nothing loaded.
    if {[sc_game number] == 0} {
      if {[sc_base numGames $base] > 0} { ::game::Load 1 }
    } else {
      # Bring the resumed game into view in that database's game list.
      ::windows::gamelist::Refresh 2
    }
  } elseif {[dict get $fromTile kind] eq "open"} {
    ::windows::gamelist::CopyGames "" [dict get $fromTile base] $toBase
  }
}

# ::windows::switcher::OpenTile id
#   A closed tile's click: open that database and show it, without going through
#   the File menu.
proc ::windows::switcher::OpenTile {id} {
  set t [::windows::switcher::Tile $id]
  if {$t eq "" || [dict get $t kind] ne "closed"} { return }
  # The File menu's own open path: the type, the PGN tag, the error message and
  # the game it lands on are decided in one place, not a second time here.
  ::file::Open [dict get $t path]
  ::windows::switcher::Refresh
}

proc ::windows::switcher::popupmenu {baseIdx w {abs_x ""} {abs_y ""} } {
  if {$abs_x eq ""} { lassign [winfo pointerxy $w] abs_x abs_y }

  set t [::windows::switcher::Tile $baseIdx]
  if {$t eq ""} { return }

  $w.menu delete 0 end
  if {[dict get $t kind] eq "closed"} {
    # A database the switcher is offering but has not opened: the operations
    # that make sense before it is open.
    set path [dict get $t path]
    $w.menu add command -label [tr FileOpen] \
      -command [list ::windows::switcher::OpenTile $baseIdx]
    $w.menu add command -label [tr ToolsOpenBaseAsTree] \
      -command [list ::file::openBaseAsTree $path]
    tk_popup $w.menu $abs_x $abs_y
    return
  }

  set baseIdx [dict get $t base]
  $w.menu add command -label "[tr NewGameListWindow]" -command "::windows::gamelist::Open $baseIdx"
  $w.menu add separator
  $w.menu add command -label [tr FileOpen] -command ::file::Open
  if {![sc_base isReadOnly $baseIdx]} {
    $w.menu add command -label [tr ToolsImportFile] -command "importPgnFile $baseIdx"
  }
  $w.menu add command -label "[tr ExportToChessBase]..." -command [list exportChessBase $baseIdx]
  if { $baseIdx != $::clipbase_db } {
    $w.menu add command -label [tr FileClose] -command [list ::file::Close $baseIdx]
    $w.menu add command -label $::tr(CompactDatabase) -command "compactDB $baseIdx"
    if { [::file::autoLoadBases.find $baseIdx] == "-1" } {
      set ::sw_DummyCheckbutton 0
      $w.menu add checkbutton -label "[tr LoadatStartup]" -variable ::sw_DummyCheckbutton \
        -command "::file::autoLoadBases.add $baseIdx"
    } else {
      set ::sw_DummyCheckbutton 1
      $w.menu add checkbutton -label "[tr LoadatStartup]" -variable ::sw_DummyCheckbutton \
        -command "::file::autoLoadBases.remove $baseIdx"
    }
    $w.menu add command -label [tr AboutDatabase] -command [list apply {{base} {
      set name [file nativename [sc_base filename $base]]
      lassign [sc_base stats $base dates] y_min y_max y_mean
      lassign [sc_base stats $base ratings] r_min r_max r_mean
      lassign [sc_base stats $base results] w d b no
      set msg ""
      if {[sc_base isReadOnly $base]} { append msg "\n[tr readonly]" }
      append msg "\n[tr YearRange] $y_min-$y_max ($y_mean)"
      append msg "\n[tr RatingRange] $r_min-$r_max ($r_mean)"
      append msg "\n[tr OprepWWins] $w [tr OprepDraws] $d [tr OprepBWins] $b"
      tk_messageBox -message $name -detail $msg -icon info
    }} $baseIdx]
  } else {
    $w.menu add command -label [tr EditReset] -command ::windows::gamelist::ClearClipbase
  }

  $w.menu add separator
  $w.menu add command -label [tr ChangeIcon] -command "changeBaseType $baseIdx"
  tk_popup $w.menu $abs_x $abs_y
}

set baseWin 0
set sw_nBases_ [sc_info limit bases]
set ::windows::switcher::wins {}

proc ::windows::switcher::Open {{w .baseWin}} {
  if {! [::win::createWindow $w [tr WindowsSwitcher]]} {
    return [::win::closeWindow $w]
  }

  ::windows::switcher::Create $w
  bind $w <Destroy> "+ if {\[string equal $w %W\]} {set ::baseWin 0}"
  bind $w <F1> { helpWindow Switcher }
}

set ::windows::switcher::nTiles 0
# The handles that have a tile. A handle is not a position: once the pool grows
# past nine, the tiles in use are 12, 20, 31 - so the tiles to hide are the ones
# that were made, not tags 1..n.
set ::windows::switcher::tileHandles {}
set ::windows::switcher::tiles {}

# One tile per database the switcher can offer: every open one, then every
# database in the bases folder that is not open. A closed tile is a database
# operation waiting to happen - opening it where the user is looking, instead of
# going through File > Open.
#
# Tile ids are the base handle for an open database, and CLOSED_ID + index for a
# closed one, so the canvas tags stay unique without a second registry.
set ::windows::switcher::closedBase 100000

# ::windows::switcher::FormatOf path
#   The format a file holds, as the window spells it.
proc ::windows::switcher::FormatOf {path} {
  switch -- [string tolower [file extension $path]] {
    .si4 { return SI4 }
    .si5 { return SI5 }
    .pgn { return PGN }
  }
  return ""
}

# ::windows::switcher::ClosedInfo path {lazy 0}
#   What a database says about itself before it is opened: its own name, its
#   game count and the icon it was given. Read once per file version, because a
#   .si5 keeps its description at the end of the namebase and finding it walks
#   the whole file - seconds for a large database, so the window must not wait
#   for it.
#
#   With lazy set, a database not read yet answers at once with a placeholder
#   (its file name, no count, the format's default icon) and is queued to be
#   read in the background; LoadPending then redraws the window as the real
#   answers arrive.
proc ::windows::switcher::ClosedInfo {path {lazy 0}} {
  variable closedInfo
  variable pendingInfo
  set stamp ""
  catch { set stamp "[file mtime $path] [file size $path]" }
  # A .si5 keeps its description and icon in the sibling namebase, which can
  # change while the index file does not.
  if {[string tolower [file extension $path]] eq ".si5"} {
    set nb "[file rootname $path].sn5"
    catch { append stamp " [file mtime $nb] [file size $nb]" }
  }
  if {[info exists closedInfo($path)] && [dict get $closedInfo($path) stamp] eq $stamp} {
    return $closedInfo($path)
  }
  set info [dict create stamp $stamp \
    name [file rootname [file tail $path]] games -1 icon -1]
  if {$lazy} {
    # A file that changed keeps what it said last time until it is re-read, so
    # the card does not flicker back to its file name.
    if {[info exists closedInfo($path)]} {
      set info [dict merge $closedInfo($path) [dict create stamp $stamp]]
    }
    if {[lsearch -exact $pendingInfo $path] < 0} {
      lappend pendingInfo $path
      ::windows::switcher::SchedulePending
    }
    return $info
  }
  if {![catch {sc_base describe $path} described] && [llength $described] >= 3} {
    if {[lindex $described 2] ne ""} { dict set info name [lindex $described 2] }
    dict set info games [lindex $described 1]
    if {[llength $described] >= 4} { dict set info icon [lindex $described 3] }
  }
  set closedInfo($path) $info
  return $info
}

set ::windows::switcher::pendingInfo {}
set ::windows::switcher::pendingAfter ""
set ::windows::switcher::pendingRedraw 0

proc ::windows::switcher::SchedulePending {} {
  variable pendingAfter
  if {$pendingAfter eq ""} {
    set pendingAfter [after 20 ::windows::switcher::LoadPending]
  }
}

# ::windows::switcher::LoadPending
#   Reads one queued database per turn of the event loop, so the window stays
#   responsive while a folder of large databases is described. The cards are
#   redrawn at most every 250 ms, and once more when the queue is empty.
proc ::windows::switcher::LoadPending {} {
  variable pendingInfo
  variable pendingAfter
  variable pendingRedraw
  set pendingAfter ""
  if {![llength $::windows::switcher::wins]} {
    set pendingInfo {}
    return
  }
  set path [lindex $pendingInfo 0]
  set pendingInfo [lrange $pendingInfo 1 end]
  if {$path ne "" && [file exists $path]} { ::windows::switcher::ClosedInfo $path }
  set now [clock milliseconds]
  if {![llength $pendingInfo] || $now - $pendingRedraw >= 250} {
    set pendingRedraw $now
    ::windows::switcher::Refresh
  }
  if {[llength $pendingInfo]} { ::windows::switcher::SchedulePending }
}

# ::windows::switcher::OpenName base
#   An open database names itself the same way a closed one does, so the card
#   reads the same before and after it is opened.
proc ::windows::switcher::OpenName {base} {
  foreach {tagname tagvalue} [sc_base extra $base] {
    if {$tagname eq "description" && $tagvalue ne ""} { return $tagvalue }
  }
  # No description: the stem, as ClosedInfo falls back to, so the card does not
  # gain an extension (foo -> foo.si4) when its database is opened.
  set fname [::file::BaseName $base]
  if {[string tolower [file extension $fname]] in {.si4 .si5 .pgn}} {
    return [file rootname $fname]
  }
  return $fname
}

proc ::windows::switcher::Tiles {} {
  variable closedBase
  variable tiles
  set tiles {}
  foreach base [sc_base list] {
    set path ""
    catch { set path [sc_base filename $base] }
    lappend tiles [dict create id $base kind open base $base path $path \
      name [::windows::switcher::OpenName $base] \
      format [::windows::switcher::FormatOf $path] games -1 icon -1]
  }
  set i 0
  foreach path [::dbselect::Scan [::dbselect::BasesDir]] {
    if {[::dbselect::IsOpen $path]} { continue }
    set info [::windows::switcher::ClosedInfo $path 1]
    lappend tiles [dict create id [expr {$closedBase + $i}] kind closed base 0 \
      path $path name [dict get $info name] \
      format [::windows::switcher::FormatOf $path] \
      games [dict get $info games] icon [dict get $info icon]]
    incr i
  }
  return $tiles
}

# ::windows::switcher::Ellipsis text font width
#   text cut to width pixels with an ellipsis, measured with the tile's own
#   font: a character count overflows as soon as the font or the DPI changes.
proc ::windows::switcher::Ellipsis {text font width} {
  if {[font measure $font $text] <= $width} { return $text }
  set s $text
  while {[string length $s] > 1 && [font measure $font "$s\u2026"] > $width} {
    set s [string range $s 0 end-1]
  }
  return "$s\u2026"
}

# ::windows::switcher::Shade colour factor
#   colour scaled towards black, as the 16-bit #rrrrggggbbbb a widget takes. The
#   card's edge is derived this way so it is visible on a light theme and on a
#   dark one without a second colour to keep in step.
proc ::windows::switcher::Shade {colour factor} {
  lassign [winfo rgb . $colour] r g b
  # A channel cannot go past white: lightening a saturated colour by 1.35 would
  # otherwise format a five-digit component, which is not a colour Tk accepts.
  return [format "#%04x%04x%04x" \
    [expr {min(65535, int($r * $factor))}] \
    [expr {min(65535, int($g * $factor))}] \
    [expr {min(65535, int($b * $factor))}]]
}

# ::windows::switcher::Mix a b fraction
#   fraction of a, the rest of b: the status line is the text colour eased
#   towards its card, so it reads as secondary without a second theme colour.
proc ::windows::switcher::Mix {a b fraction} {
  lassign [winfo rgb . $a] r1 g1 b1
  lassign [winfo rgb . $b] r2 g2 b2
  return [format "#%04x%04x%04x" \
    [expr {int($r1 * $fraction + $r2 * (1 - $fraction))}] \
    [expr {int($g1 * $fraction + $g2 * (1 - $fraction))}] \
    [expr {int($b1 * $fraction + $b2 * (1 - $fraction))}]]
}

# ::windows::switcher::CardColors
#   card, text, edge, selected card, selected text - read from the theme on
#   every refresh, so a theme switch does not leave tiles in the old colours.
proc ::windows::switcher::CardColors {} {
  set bg [ttk::style lookup . -fieldbackground "" [ttk::style lookup . -background "" #d9d9d9]]
  set fg [ttk::style lookup . -foreground "" black]
  set sel [ttk::style lookup Treeview -selectbackground "" steelBlue]
  set selFg [ttk::style lookup Treeview -selectforeground "" white]
  # The edge goes away from the card: darker on a light theme, lighter on a dark
  # one, because a shade of a dark grey is another dark grey.
  lassign [winfo rgb . $bg] r g b
  set luma [expr {($r + $g + $b) / 3.0 / 65535.0}]
  set edge [::windows::switcher::Shade $bg [expr {$luma > 0.5 ? 0.86 : 1.35}]]
  return [list $bg $fg $edge $sel $selFg]
}

# ::windows::switcher::hoverTile f on
#   The pointer is over a card: show its edge, unless it is already the current
#   database's card.
proc ::windows::switcher::hoverTile {f on} {
  if {![winfo exists $f]} { return }
  set t [::windows::switcher::Tile [string range $f [expr {[string last .f $f] + 2}] end]]
  if {$t eq "" || ([dict get $t kind] eq "open" && [dict get $t base] == $::curr_db)} { return }
  lassign [::windows::switcher::CardColors] bg fg edge sel selFg
  $f configure -highlightbackground [expr {$on ? $sel : $edge}]
}

proc ::windows::switcher::CreateTile {w id} {
  set f $w.c.f$id
  # A tile is a card, not an icon with text next to it: a filled box with a
  # one-pixel edge, the icon inside it at the left and two lines of text at its
  # right. Plain widgets, not ttk ones, so the fill follows the theme colour the
  # tile is given on every refresh.
  frame $f -borderwidth 0 -relief flat -highlightthickness 1 -padx 0 -pady 0
  $w.c create window 0 0 -window $f -anchor nw -tag tag$id
  if {[lsearch -exact $::windows::switcher::tileHandles $id] < 0} {
    lappend ::windows::switcher::tileHandles $id
  }

  if {[lsearch -exact [font names] switcher_mark] < 0} {
    # The format mark is set in the window's own face, at twice the text size
    # and bold, so it reads as a watermark on the card rather than as a label.
    font create switcher_mark -family [font actual font_Small -family] \
      -size [expr {abs([font actual font_Small -size]) * 2}] -weight bold
  }
  label $f.img -image dbt0 -borderwidth 0 -padx 0 -pady 0
  label $f.mark -anchor e -font switcher_mark -borderwidth 0
  # The two text lines live in one container, so the card centres that block as
  # a whole instead of spreading the lines apart to fill the height.
  frame $f.body -borderwidth 0 -padx 0 -pady 0
  label $f.body.name -anchor w -justify left -font font_SmallBold -borderwidth 0
  label $f.body.meta -anchor w -justify left -font font_Tiny -borderwidth 0
  grid $f.body.name -row 0 -column 0 -sticky w
  grid $f.body.meta -row 1 -column 0 -sticky w
  grid $f.img -row 0 -column 0 -padx {8 9} -sticky w
  grid $f.body -row 0 -column 1 -sticky w
  grid $f.mark -row 0 -column 2 -padx {6 8} -sticky e
  grid columnconfigure $f 1 -weight 1
  grid rowconfigure $f 0 -weight 1

  foreach win {"" .img .body .body.name .body.meta .mark} {
    bind $f$win <ButtonPress-1> [list ::windows::switcher::pressMouseEvent $id $w]
    bind $f$win <ButtonRelease-1> [list ::windows::switcher::releaseMouseEvent $id %X %Y $w]
    bind $f$win <Enter> [list ::windows::switcher::hoverTile $f 1]
    bind $f$win <Leave> [list ::windows::switcher::hoverTile $f 0]
  }
  menu $f.menu -tearoff 0
  foreach win {"" .img .body .body.name .body.meta .mark} {
    bind $f$win <ButtonPress-$::MB3> "::windows::switcher::popupmenu $id $f %X %Y"
  }
}

proc ::windows::switcher::Create {{w}} {
  ttk::frame $w.border
  grid $w.border -sticky news
  grid rowconfigure $w 0 -weight 1
  grid columnconfigure $w 0 -weight 1
  # This window's tiles, not the last window's: reopening the Switcher builds
  # them again.
  set ::windows::switcher::tileHandles {}
  canvas $w.c -highlightthickness 0 -borderwidth 4 -relief flat
  autoscrollBars y $w.border $w.c
  applyThemeStyle TLabel $w.c

  for {set i 1} {$i <= $::sw_nBases_} {incr i} {
    ::windows::switcher::CreateTile $w $i
  }
  bind $w <<NotifyFilter>> [list apply {{w} {
    lassign %d dbase filter
    if {$filter eq "dbfilter"} { ::windows::switcher::Update_ $w }
  }} $w]
  bind $w <Configure> "+if {\"%W\" eq \"$w\"} {
    ::windows::switcher::Update_ %W
  }"
  # The canvas is the widget whose width decides the number of columns, and it
  # gets that width a moment after the window is mapped.
  bind $w.c <Configure> [list apply {{w} {
    set c $w.c
    if {[info exists ::windows::switcher::canvasWidth($c)]
        && $::windows::switcher::canvasWidth($c) == [winfo width $c]} { return }
    set ::windows::switcher::canvasWidth($c) [winfo width $c]
    if {$::windows::switcher::canvasWidth($c) > 1} { ::windows::switcher::Update_ $w }
  }} $w]
  # A theme switch recolours every card. Tk sends the event once per toplevel,
  # but the restyle that follows sends Configure events of its own, so the
  # refresh is put off until the window is idle: one relayout, not a storm.
  catch { bind [winfo toplevel $w] <<ThemeChanged>> "+::windows::switcher::ThemeChanged" }
  bind $w <Destroy> { set idx [lsearch $::windows::switcher::wins %W]; set ::windows::switcher::wins [lreplace $::windows::switcher::wins $idx $idx] }
  lappend ::windows::switcher::wins $w

  after idle "::windows::switcher::Update_ $w"
}

proc ::windows::switcher::calcSpace {{w} {selected}} {
  global numBaseTypeIcons

  variable tiles
  set tiles [::windows::switcher::Tiles]

  foreach id $::windows::switcher::tileHandles {
    if {[winfo exists $w.c.f$id]} { $w.c itemconfigure tag$id -state hidden }
  }

  # The tile is as wide as the longest name needs, capped: measured, not
  # counted, so a bigger font or a HiDPI screen does not push names into the
  # neighbouring tile.
  set nameWidth 0
  foreach t $tiles {
    set label [::windows::switcher::TileName $t]
    set px [font measure font_SmallBold $label]
    if {$px > $nameWidth} { set nameWidth $px }
  }
  if {$nameWidth > 190} { set nameWidth 190 }
  if {$nameWidth < 80} { set nameWidth 80 }
  # The format mark is as wide as the widest one at the watermark size, and the
  # name gets its own measured width beside it.
  set markWidth 0
  foreach t $tiles {
    set mark [dict get $t format]
    if {$mark eq ""} { continue }
    set px [font measure switcher_mark $mark]
    if {$px > $markWidth} { set markWidth $px }
  }
  # name + the icon column (icon, its two margins) + the mark + the card's edge
  # and the few pixels grid keeps for itself; measured, so the name is never cut
  # for space the tile does not actually need.
  set tileWidth [expr {$nameWidth + 70 + ($markWidth > 0 ? $markWidth + 8 : 0)}]

  lassign [::windows::switcher::CardColors] card fgColor edge selBg selFg

  foreach t $tiles {
    set id [dict get $t id]
    if {![winfo exists $w.c.f$id]} { ::windows::switcher::CreateTile $w $id }
    set f $w.c.f$id
    set open [expr {[dict get $t kind] eq "open"}]
    set color $card
    set textColor $fgColor
    set tileEdge $edge
    if {$open && [dict get $t base] == $selected} {
      set color $selBg
      set textColor $selFg
      set tileEdge $selBg
    }

    set dbtype [::windows::switcher::TileIcon $t]
    $f.img configure -image dbt$dbtype
    if {$open} {
      set txt [::windows::gamelist::filterText "" [dict get $t base]]
      array set baseMem [sc_base memory [dict get $t base]]
      set meta "$txt \u00B7 [::dbselect::Bytes $baseMem(total)]"
    } else {
      set meta [::tr DBStatusClosed]
    }
    $f.mark configure -background $color -text [dict get $t format] \
      -foreground [::windows::switcher::Mix $textColor $color 0.30]

    $f configure -background $color
    $f.body configure -background $color
    $f.body.name configure -background $color -foreground $textColor \
      -text [::windows::switcher::Ellipsis [::windows::switcher::TileName $t] \
                 font_SmallBold $nameWidth]
    $f.body.meta configure -background $color -text $meta \
      -foreground [::windows::switcher::Mix $textColor $color 0.72]
    $f.img configure -background $color
    grid propagate $f 0
    if {[$f cget -width] != $tileWidth || [$f cget -height] != 52} {
      $f configure -width $tileWidth -height 52
    }
    if {[$f cget -highlightbackground] ne $tileEdge} {
      $f configure -highlightbackground $tileEdge
    }
    $w.c itemconfigure tag$id -state normal
  }

  return [list [llength $tiles] [expr {$tileWidth + 10}] 62]
}

# ::windows::switcher::TileName tile
#   What a tile calls its database: the file name for an open one, the file name
#   for a folder one, and the description when the folder row has one.
proc ::windows::switcher::TileName {tile} {
  return [dict get $tile name]
}

# ::windows::switcher::TileIcon tile
#   The icon the database was given. A closed one carries it in its own header
#   or namebase, so the card can show it before the database is opened; a PGN
#   has nowhere to keep one, so it takes the icon remembered for that file and
#   the PGN icon when it has none.
proc ::windows::switcher::TileIcon {tile} {
  global numBaseTypeIcons
  set icon -1
  if {[dict get $tile kind] eq "open"} {
    set icon [getBaseType [dict get $tile base]]
  } else {
    set icon [dict get $tile icon]
    set path [dict get $tile path]
    if {[dict get $tile format] eq "PGN"} {
      set remembered -1
      set key [::file::pgnIconKey $path]
      if {[info exists ::pgnBaseType($key)]
          && [string is integer -strict $::pgnBaseType($key)]} {
        set remembered $::pgnBaseType($key)
      }
      if {$icon < 0 || $icon >= $numBaseTypeIcons} { set icon $remembered }
      # 3 is the "PGN format file" icon in the switcher's own icon list
      if {$icon < 0 || $icon >= $numBaseTypeIcons} { set icon 3 }
    }
  }
  if {$icon < 0 || $icon >= $numBaseTypeIcons} { set icon 0 }
  return $icon
}

proc ::windows::switcher::Draw {{w} {numColumns} {iconWidth} {iconHeight} } {
  variable tiles
  set numRows 0
  set column 0
  set x 0
  set y 0
  foreach t $tiles {
    set id [dict get $t id]
    $w.c coords tag$id [expr {$x + 5}] [expr {$y + 5}]
    incr column
    if {$x == 0} { incr numRows }
    if {$column == $numColumns} {
      set column 0
      set x 0
      incr y $iconHeight
    } else {
      incr x $iconWidth
    }
  }

  if {$numRows < 1} { set numRows 1 }
  set right [expr {$numColumns * $iconWidth}]
  set bottom [expr {$numRows * $iconHeight}]
  set region [list 0 0 $right $bottom]
  if {[$w.c cget -scrollregion] ne $region} { $w.c configure -scrollregion $region }
}

proc ::windows::switcher::ThemeChanged {} {
  variable themePending
  if {[info exists themePending]} { return }
  set themePending 1
  after idle {
    unset -nocomplain ::windows::switcher::themePending
    ::windows::switcher::Refresh
  }
}

proc ::windows::switcher::Refresh {{base ""}} {
  foreach w $::windows::switcher::wins {
    ::windows::switcher::Update_ $w
  }
}

proc ::windows::switcher::Update_ {w} {
  variable updating
  # Sizing the cards makes the docked pane ask for a new size, which comes back
  # as a Configure and would call this again: an unguarded pass is a relayout
  # storm (measured: 279 relayouts for one theme switch).
  if {[info exists updating($w)]} { return }
  set updating($w) 1
  try {
    ::windows::switcher::Layout_ $w
  } finally {
    unset -nocomplain updating($w)
  }
}

proc ::windows::switcher::Layout_ {w} {
  set curr_base $::curr_db
  set space [::windows::switcher::calcSpace $w $curr_base]
  set n_bases [lindex $space 0]
  set iconWidth [lindex $space 1]
  set iconHeight [lindex $space 2]

  # The first refresh runs before the canvas has been mapped and is one pixel
  # wide, which laid every tile out in a single column until a database was
  # opened. Take the window's width then, and let the canvas's own Configure
  # re-run this once it has its real width.
  set canvasWidth [winfo width $w.c]
  if {$canvasWidth <= 1} { set canvasWidth [winfo width $w] }
  set numColumns [expr {int($canvasWidth / $iconWidth)}]
  if {$numColumns < 1} { set numColumns 1 }
  ::windows::switcher::Draw $w $numColumns $iconWidth $iconHeight
}

# Write the Change Icon tree's style before any window exists; ::configure_style
# and changeBaseType keep it in step with the theme.
catch { ::windows::switcher::Style }
