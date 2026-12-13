-- Impressora 3D (nitro/sys/impressora.lua)
-- Carregado pelo sistema quando o app e aberto. Recebe A (a API do Nitro OS).
-- Modos: Fixos (modelos prontos) e Grade (modelo livre em 12 camadas).
return function(A, ...)
  local T = A.T
  local C = A.C
  local cl = A.cl
  local put = A.put
  local rect = A.rect
  local setWinGeom = A.setWinGeom
  local ulen = A.ulen

  local PRINT_MODELS = {
    { key = "pCube", boxes = { { 0, 0, 0, 16, 16, 16 } } },
    { key = "pPillar", boxes = { { 5, 0, 5, 11, 16, 11 } } },
    { key = "pSlab", boxes = { { 0, 0, 0, 16, 4, 16 } } },
    { key = "pStairs", boxes = { { 0, 0, 0, 16, 8, 16 }, { 0, 8, 8, 16, 16, 16 } } },
  }
  local PRINT_TEXTURES = {
    { key = "pStone", name = "stone" },
    { key = "pCobble", name = "cobblestone" },
    { key = "pWood", name = "planks_oak" },
    { key = "pIron", name = "iron_block" },
  }

  -- Paleta da grade: cor na tela e nome do bloco na impressora (mesma ordem de PRINT_TEXTURES)
  local PALETA = {
    { rotulo = "Pedra", cor = 0x9E9E9E },
    { rotulo = "Pedregulho", cor = 0x6B6B6B },
    { rotulo = "Madeira", cor = 0xA0662E },
    { rotulo = "Ferro", cor = 0xE0E0E0 },
  }

  -- Modelo livre: grade 8x8 de celulas de 2x2 unidades; 12 camadas de 1 unidade de altura
  local GRID_N, LAYERS = 8, 12
  local MAX_SHAPES = 32   -- limite de blocos (caixas) por modelo; ajuste se a impressora aceitar mais
  local CELL_W = 3        -- largura de cada celula na tela (em colunas)

  local function printerApp()
    local win = { title = T.mPrinter, live = true }
    setWinGeom(win, 70, 22)
    local ix, iw = win.x + 2, win.w - 4
    local st = {
      modo = "fixo",       -- "fixo" ou "grade"
      model = 1, tex = 1, qty = 1,
      layer = 1,
      cor = 1,             -- indice da paleta (1..4) usado ao pintar
      grade = {},          -- grade[camada][z][x] = indice da paleta (0 = vazio)
      msg = "", msgColor = C.warn,
    }
    local OPT_X = ix + 9

    local function getPrinter()
      local addr = cl.list("printer3d")()
      return addr and cl.proxy(addr) or nil
    end

    local function printerState(p)
      local ok, status, progress = pcall(p.status)
      if not ok then return "idle", 0 end
      local prog = tonumber(progress) or 0
      if prog > 1 then prog = prog / 100 end
      if prog < 0 then prog = 0 end
      return status, prog
    end

    local function rowRects(list)
      local out, x = {}, OPT_X
      for i, item in ipairs(list) do
        local text = " " .. T[item.key] .. " "
        out[#out + 1] = { idx = i, x = x, text = text }
        x = x + ulen(text) + 1
      end
      return out
    end

    local function drawRow(y, label, list, selected)
      put(ix, y, label .. ":", C.dim, C.panel)
      for _, r in ipairs(rowRects(list)) do
        if r.idx == selected then
          put(r.x, y, r.text, C.bg, C.accent)
        else
          put(r.x, y, r.text, C.text, 0x333333)
        end
      end
    end

    local function printLabel() return " " .. T.pPrint .. " " end

    -- Retangulos da grade: junta celulas iguais em caixas (menos blocos a imprimir)
    local function gerarCaixas(grade)
      local caixas = {}
      for layer = 1, LAYERS do
        local camada = grade[layer] or {}
        for p = 1, #PALETA do
          local abertas = {}
          for z = 1, GRID_N do
            local linha = camada[z] or {}
            local runs, x = {}, 1
            while x <= GRID_N do
              if linha[x] == p then
                local x1 = x
                while x <= GRID_N and linha[x] == p do x = x + 1 end
                runs[#runs + 1] = { x1, x - 1 }
              else
                x = x + 1
              end
            end
            local proximas = {}
            for _, r in ipairs(runs) do
              local chave = r[1] .. ":" .. r[2]
              local b = abertas[chave]
              if b and b.z2 == z - 1 then
                b.z2 = z
              else
                b = { x1 = r[1], x2 = r[2], z1 = z, z2 = z, layer = layer, p = p }
                caixas[#caixas + 1] = b
              end
              proximas[chave] = b
            end
            abertas = proximas
          end
        end
      end
      return caixas
    end

    local function imprimirGrade(p)
      local caixas = gerarCaixas(st.grade)
      if #caixas == 0 then error("modelo vazio", 0) end
      if #caixas > MAX_SHAPES then
        error("modelo com " .. #caixas .. " blocos (maximo " .. MAX_SHAPES .. ")", 0)
      end
      p.reset()
      p.setLabel("Modelo livre")
      for _, b in ipairs(caixas) do
        local tex = PRINT_TEXTURES[b.p]
        local added, reason = p.addShape(
          (b.x1 - 1) * 2, b.layer - 1, (b.z1 - 1) * 2,
          b.x2 * 2, b.layer, b.z2 * 2,
          tex.name
        )
        if not added then error(tostring(reason or "addShape"), 0) end
      end
      local started, reason = p.commit(st.qty)
      if not started then error(tostring(reason or "commit"), 0) end
    end

    local function imprimirFixo(p)
      local model, tex = PRINT_MODELS[st.model], PRINT_TEXTURES[st.tex]
      p.reset()
      p.setLabel(T[model.key])
      for _, b in ipairs(model.boxes) do
        local added, reason = p.addShape(b[1], b[2], b[3], b[4], b[5], b[6], tex.name)
        if not added then error(tostring(reason or "addShape"), 0) end
      end
      local started, reason = p.commit(st.qty)
      if not started then error(tostring(reason or "commit"), 0) end
    end

    local function doPrint()
      local p = getPrinter()
      if not p then return end
      local ok, err = pcall(function()
        if st.modo == "grade" then imprimirGrade(p) else imprimirFixo(p) end
      end)
      if ok then
        st.msg, st.msgColor = T.pStarted, C.ok
      else
        st.msg, st.msgColor = string.format(T.pFail, tostring(err)), C.err
      end
    end

    -- Posicoes dos botoes da grade (usadas na tela e no toque)
    local function layerRects()
      local out, x = {}, ix
      for i = 1, LAYERS do
        local text = " " .. i .. " "
        out[#out + 1] = { idx = i, x = x, w = ulen(text), text = text }
        x = x + ulen(text) + 1
      end
      return out
    end

    local function gridOrigin()
      return ix + 2, win.y + 7
    end

    local function paletteRects()
      local out, x = {}, ix
      local items = { { rotulo = " Apagar ", idx = 0 } }
      for i, p in ipairs(PALETA) do items[#items + 1] = { rotulo = " " .. p.rotulo .. " ", idx = i } end
      for _, it in ipairs(items) do
        out[#out + 1] = { idx = it.idx, x = x, w = ulen(it.rotulo), text = it.rotulo }
        x = x + ulen(it.rotulo) + 1
      end
      return out
    end

    local function drawGrade(y)
      -- botoes de camada
      for _, r in ipairs(layerRects()) do
        if r.idx == st.layer then
          put(r.x, y + 2, r.text, C.bg, C.accent)
        else
          put(r.x, y + 2, r.text, C.text, 0x333333)
        end
      end
      -- grade da camada atual
      local gx0, gy0 = gridOrigin()
      -- moldura da grade
      rect(gx0 - 1, gy0 - 1, GRID_N * CELL_W + 2, GRID_N + 2, C.barbg)
      local camada = st.grade[st.layer] or {}
      for z = 1, GRID_N do
        for x = 1, GRID_N do
          local v = (camada[z] and camada[z][x]) or 0
          local xx = gx0 + (x - 1) * CELL_W
          local yy = gy0 + (z - 1)
          if v == 0 then
            -- celula vazia: fundo escuro com ponto, para ver o quadriculado
            put(xx, yy, string.rep(" ", CELL_W), C.dim, 0x202020)
            put(xx + math.floor(CELL_W / 2), yy, ".", C.dim, 0x202020)
          else
            -- celula pintada: bloco inteiro na cor do material, sem espaco entre celulas
            put(xx, yy, string.rep(" ", CELL_W), C.text, PALETA[v].cor)
          end
        end
      end
      -- paleta
      for _, r in ipairs(paletteRects()) do
        local selecionado = (r.idx == st.cor and r.idx ~= 0)
        if r.idx == 0 then
          put(r.x, y + 10, r.text, C.bg, C.err)
        elseif selecionado then
          put(r.x, y + 10, r.text, C.bg, PALETA[r.idx].cor)
        else
          put(r.x, y + 10, r.text, C.text, 0x333333)
        end
      end
      -- acoes: imprimir, quantidade, limpar camada, limpar tudo
      local linha = y + 12
      put(ix, linha, printLabel(), C.bg, C.ok)
      local qx = ix + ulen(printLabel()) + 2
      put(qx, linha, " - ", C.bg, C.accent)
      put(qx + 3, linha, string.format("%2d", st.qty), C.text, C.panel)
      put(qx + 6, linha, " + ", C.bg, C.accent)
      put(qx + 10, linha, " Limpar camada ", C.bg, C.warn)
      put(qx + 26, linha, " Limpar tudo ", C.bg, C.err)
    end

    win.body = function(self)
      rect(self.x + 1, self.y + 1, self.w - 2, self.h - 2, C.panel)
      local p = getPrinter()
      if not p then
        put(ix, self.y + 3, T.pNone, C.err, C.panel, iw)
        put(ix, self.y + 5, T.pHint, C.dim, C.panel, iw)
        return
      end
      local status, prog = printerState(p)
      local busy = (status == "busy")
      local stateText = busy and string.format("%s %d%%", T.pBusy, math.floor(prog * 100)) or T.pIdle
      put(ix, self.y + 1, T.pState .. ": " .. stateText, busy and C.warn or C.ok, C.panel, iw)
      rect(ix, self.y + 2, iw, 1, C.barbg)
      if busy then rect(ix, self.y + 2, math.floor(iw * prog), 1, C.accent) end

      -- abas: Fixos | Grade
      local abaFixo = (st.modo == "fixo") and C.bg or C.text
      put(ix, self.y + 3, " Fixos ", abaFixo, (st.modo == "fixo") and C.accent or 0x333333)
      put(ix + 8, self.y + 3, " Grade ", (st.modo == "grade") and C.bg or C.text,
        (st.modo == "grade") and C.accent or 0x333333)

      if st.modo == "grade" then
        drawGrade(self.y + 3)
      else
        drawRow(self.y + 5, T.pModel, PRINT_MODELS, st.model)
        drawRow(self.y + 6, T.pTex, PRINT_TEXTURES, st.tex)
        put(ix, self.y + 7, T.pQty .. ":", C.dim, C.panel)
        put(OPT_X, self.y + 7, " - ", C.bg, C.accent)
        put(OPT_X + 4, self.y + 7, string.format("%2d", st.qty), C.text, C.panel)
        put(OPT_X + 8, self.y + 7, " + ", C.bg, C.accent)
        put(ix, self.y + 9, printLabel(), C.bg, C.ok)
      end

      if st.msg ~= "" then put(ix, self.y + 20, st.msg, st.msgColor, C.panel, iw) end
    end

    win.onTouch = function(self, x, y, btn)
      if not getPrinter() then return false end

      -- abas
      if y == self.y + 3 then
        if x >= ix and x < ix + 7 then st.modo = "fixo"; return true end
        if x >= ix + 8 and x < ix + 16 then st.modo = "grade"; return true end
      end

      if st.modo == "grade" then
        -- camadas
        if y == self.y + 5 then
          for _, r in ipairs(layerRects()) do
            if x >= r.x and x < r.x + r.w then st.layer = r.idx; return true end
          end
        end
        -- grade: esquerdo pinta, direito apaga
        local gx0, gy0 = gridOrigin()
        local cx = math.floor((x - gx0) / CELL_W) + 1
        local cz = (y - gy0) + 1
        if cx >= 1 and cx <= GRID_N and cz >= 1 and cz <= GRID_N and x >= gx0 then
          st.grade[st.layer] = st.grade[st.layer] or {}
          st.grade[st.layer][cz] = st.grade[st.layer][cz] or {}
          if btn == 1 then
            st.grade[st.layer][cz][cx] = 0
          else
            st.grade[st.layer][cz][cx] = st.cor
          end
          return true
        end
        -- paleta
        if y == self.y + 10 then
          for _, r in ipairs(paletteRects()) do
            if x >= r.x and x < r.x + r.w then
              if r.idx == 0 then st.cor = 1 else st.cor = r.idx end
              return true
            end
          end
        end
        -- acoes
        if y == self.y + 12 then
          local qx = ix + ulen(printLabel()) + 2
          if x >= ix and x < ix + ulen(printLabel()) then
            doPrint(); return true
          elseif x >= qx and x < qx + 3 then
            st.qty = math.max(1, st.qty - 1); return true
          elseif x >= qx + 6 and x < qx + 9 then
            st.qty = math.min(16, st.qty + 1); return true
          elseif x >= qx + 10 and x < qx + 24 then
            st.grade[st.layer] = {}; st.msg, st.msgColor = "Camada " .. st.layer .. " limpa", C.dim; return true
          elseif x >= qx + 26 and x < qx + 38 then
            st.grade = {}; st.msg, st.msgColor = "Modelo limpo", C.dim; return true
          end
        end
        return false
      end

      -- modo fixo (igual antes)
      if y == self.y + 5 then
        for _, r in ipairs(rowRects(PRINT_MODELS)) do
          if x >= r.x and x < r.x + ulen(r.text) then st.model = r.idx; return true end
        end
      elseif y == self.y + 6 then
        for _, r in ipairs(rowRects(PRINT_TEXTURES)) do
          if x >= r.x and x < r.x + ulen(r.text) then st.tex = r.idx; return true end
        end
      elseif y == self.y + 7 then
        if x >= OPT_X and x < OPT_X + 3 then
          st.qty = math.max(1, st.qty - 1); return true
        elseif x >= OPT_X + 8 and x < OPT_X + 11 then
          st.qty = math.min(16, st.qty + 1); return true
        end
      elseif y == self.y + 9 and x >= ix and x < ix + ulen(printLabel()) then
        doPrint(); return true
      end
      return false
    end

    win.onKey = function(self, char, code)
      if not getPrinter() then return false end
      if code == 28 then
        doPrint(); return true
      elseif char == 43 or char == 61 then
        st.qty = math.min(16, st.qty + 1); return true
      elseif char == 45 then
        st.qty = math.max(1, st.qty - 1); return true
      end
      if st.modo == "grade" then
        if code == 200 then
          st.layer = math.max(1, st.layer - 1); return true
        elseif code == 208 then
          st.layer = math.min(LAYERS, st.layer + 1); return true
        end
      end
      return false
    end

    return win
  end

  ---------------------------------------------------------------- app Impressora
  return printerApp(...)
end
