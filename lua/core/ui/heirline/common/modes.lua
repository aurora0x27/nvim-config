local M = {}

M.MODE_NAME = {
  n = 'NORMAL',
  no = 'O-PENDING',
  nov = 'O-PENDING',
  noV = 'O-PENDING',
  ['no\22'] = 'O-PENDING',
  niI = 'NORMAL',
  niR = 'NORMAL',
  niV = 'NORMAL',
  nt = 'NORMAL',
  v = 'VISUAL',
  vs = 'VISUAL',
  V = 'V-LINE',
  Vs = 'V-LINE',
  ['\22'] = 'V-BLOCK',
  ['\22s'] = 'V-BLOCK',
  s = 'SELECT',
  S = 'S-LINE',
  ['\19'] = 'S-BLOCK',
  i = 'INSERT',
  ic = 'INSERT',
  ix = 'INSERT',
  R = 'REPLACE',
  Rc = 'REPLACE',
  Rx = 'REPLACE',
  Rv = 'V-REPLACE',
  Rvc = 'V-REPLACE',
  Rvx = 'V-REPLACE',
  c = 'COMMAND',
  cv = 'EX',
  ce = 'EX',
  r = 'CONFIRM',
  rm = 'MORE',
  ['r?'] = 'CONFIRM',
  ['!'] = 'SHELL',
  t = 'TERMINAL',
}

local ctrl_v = string.char(22)
local ctrl_s = string.char(19)

M.MODE_HL = {
  -- NORMAL family
  n = 'normal',
  no = 'normal',
  nov = 'normal',
  noV = 'normal',
  ['no' .. ctrl_v] = 'normal',
  niI = 'normal',
  niR = 'normal',
  niV = 'normal',
  nt = 'normal',

  -- VISUAL family
  v = 'visual',
  vs = 'visual',
  V = 'visual',
  Vs = 'visual',
  [ctrl_v] = 'visual',
  [ctrl_v .. 's'] = 'visual',

  -- SELECT family
  s = 'select',
  S = 'select',
  [ctrl_s] = 'select',

  -- INSERT family
  i = 'insert',
  ic = 'insert',
  ix = 'insert',

  -- REPLACE family
  R = 'replace',
  Rc = 'replace',
  Rx = 'replace',
  Rv = 'replace',
  Rvc = 'replace',
  Rvx = 'replace',

  -- command family
  c = 'command',
  cv = 'command',
  ce = 'command',

  -- EX mode (still command-like)
  r = 'confirm', -- "hit-enter" / confirm popup
  rm = 'confirm', -- "more"
  ['r?'] = 'confirm', -- confirm query
  ['!'] = 'command', -- shell-command mode in cmdline

  -- TERMINAL
  t = 'terminal',
}

return M
