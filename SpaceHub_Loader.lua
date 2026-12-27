--// Space Hub Loader · publicaciones
local LIB_URL = "https://raw.githubusercontent.com/hernapepellote2011-star/Official-space-hub/refs/heads/main/Space_Hub_Library_v1.6.0.lua"
local AUTOR = "hernapepellote2011"
local CARPETA = "SpaceHubPosts"

local SpaceHub = loadstring(game:HttpGet(LIB_URL))()
local Window

local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = padre
	return o
end
local function redondo(o, r)
	crear("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end
local function texto(padre, orden, txt, tam, color, fuente)
	return crear("TextLabel", {
		LayoutOrder = orden, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Text = txt, TextSize = tam, TextColor3 = color,
		Font = fuente or Enum.Font.Gotham, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	}, padre)
end
local BLANCO = Color3.fromRGB(232, 234, 255)
local GRIS = Color3.fromRGB(154, 160, 208)
local function avisar(t, c)
	SpaceHub:Notify({ Title = t, Content = c, Duration = 4 })
end

--// Componente nuevo de la librería: tarjeta de publicación
SpaceHub._extensions = SpaceHub._extensions or {}
SpaceHub._extensions.CreatePost = { fn = function(ctx, p)
	local card = crear("Frame", {
		LayoutOrder = ctx.NextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(30, 33, 43), BorderSizePixel = 0,
	}, ctx.Page)
	redondo(card, 12)
	crear("UIStroke", { Color = Color3.fromRGB(110, 114, 130), Thickness = 1.5 }, card)
	crear("UIPadding", {
		PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
	}, card)
	crear("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, card)

	local cab = crear("Frame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 }, card)
	local avatar = crear("TextLabel", {
		Size = UDim2.fromOffset(40, 40), BackgroundColor3 = Color3.fromRGB(44, 50, 112),
		Text = p.Icon, TextSize = 20, Font = Enum.Font.GothamBold, TextColor3 = BLANCO,
	}, cab)
	redondo(avatar, 20)
	crear("TextLabel", {
		Position = UDim2.fromOffset(50, 2), Size = UDim2.new(1, -50, 0, 18), BackgroundTransparency = 1,
		Text = AUTOR, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = BLANCO,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, cab)
	crear("TextLabel", {
		Position = UDim2.fromOffset(50, 21), Size = UDim2.new(1, -50, 0, 16), BackgroundTransparency = 1,
		Text = "#" .. p.Tag .. "  ·  " .. math.ceil(#p.Code / 1024) .. " KB", Font = Enum.Font.Gotham,
		TextSize = 11, TextColor3 = GRIS, TextXAlignment = Enum.TextXAlignment.Left,
	}, cab)

	texto(card, 2, p.Title, 16, BLANCO, Enum.Font.GothamBold)
	texto(card, 3, p.Description, 12, GRIS)

	local fila = crear("Frame", { LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, card)
	crear("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
	}, fila)
	local function boton(orden, txt, color)
		local b = crear("TextButton", {
			LayoutOrder = orden, Size = UDim2.new(1 / 3, -6, 1, 0), BackgroundColor3 = color,
			Text = txt, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
		}, fila)
		redondo(b, 8)
		return b
	end

	local run = boton(1, "▶ Ejecutar", Color3.fromRGB(35, 150, 85))
	local ocupado = false
	run.Activated:Connect(function()
		if ocupado then return end
		ocupado = true
		run.Text = "Cargando..."
		local fn, err = loadstring(p.Code, p.Title)
		if not fn then
			avisar("Error en " .. p.Title, tostring(err))
			run.Text, ocupado = "▶ Ejecutar", false
			return
		end
		Window:Hide() -- deja libre la pantalla para el script
		task.spawn(function()
			local ok, e = pcall(fn)
			if not ok then
				warn("[Loader] " .. p.Title .. ": " .. tostring(e))
				avisar("Error en " .. p.Title, tostring(e))
			end
		end)
		task.delay(1.5, function()
			run.Text, ocupado = "▶ Ejecutar", false
		end)
	end)

	boton(2, "Copiar", Color3.fromRGB(70, 75, 95)).Activated:Connect(function()
		local f = setclipboard or toclipboard
		local ok = f and pcall(f, p.Code)
		avisar(ok and "Copiado" or "No se pudo copiar", ok and "Si llega cortado, usa Guardar." or p.Title)
	end)

	boton(3, "Guardar", Color3.fromRGB(70, 75, 95)).Activated:Connect(function()
		local ok = pcall(function()
			if makefolder and isfolder and not isfolder(CARPETA) then makefolder(CARPETA) end
			writefile(CARPETA .. "/" .. p.File, p.Code)
		end)
		avisar(ok and "Guardado" or "No se pudo guardar", ok and (CARPETA .. "/" .. p.File) or "Tu executor no permite writefile.")
	end)

	ctx.Register(p.Title, "Publicación", card, ctx.Tab)
	return card
end }

--// Código de cada publicación
local POSTS = {}

POSTS[#POSTS + 1] = {
	Title = "Claude Browser", File = "ClaudeBrowser.lua", Icon = "🌐", Tag = "Navegador",
	Description = "Navegador dentro de Roblox con pestañas, búsqueda, imágenes, traductor automático e IA Gemini (con tu propia clave).",
	Code = [====[
-- Claude Browser (Roblox) + traductor automático estilo Chrome (deshacer / rehacer)
-- v3: imágenes más fiables · cajas de texto y formularios de las webs · selector de texto
--     (mantén pulsada una palabra: Seleccionar todo / Copiar / Abrir)
-- Resultados con diseño de Google + "Visión general creada por IA" (Gemini + Búsqueda de Google)
-- Iconos: modo claro / modo oscuro
-- Tutorial de la clave de Gemini dentro del navegador (menú ⋮ → "Clave de Gemini (tutorial)")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

----------------------------------------------------------------- AJUSTES
local LOGO_URL = "https://raw.githubusercontent.com/hernapepellote2011-star/Nav/main/5968863.png"
local TR_ICON_LIGHT = "https://raw.githubusercontent.com/hernapepellote2011-star/Icon-traslator/main/Icono%20modo%20claro.png"
local TR_ICON_DARK = "https://raw.githubusercontent.com/hernapepellote2011-star/Icon-traslator/main/Icono%20modo%20oscuro.png"
local GEMINI_MODEL = "gemini-flash-latest"

local TR_LANGS = {
	{id = "es", name = "Español"},
	{id = "en", name = "English"},
	{id = "pt", name = "Português"},
	{id = "fr", name = "Français"},
	{id = "de", name = "Deutsch"},
	{id = "it", name = "Italiano"},
	{id = "ja", name = "日本語"},
	{id = "zh-CN", name = "中文"},
	{id = "ko", name = "한국어"},
	{id = "ru", name = "Русский"},
	{id = "ar", name = "العربية"},
}

----------------------------------------------------------------- GUI raíz
local function rootGui()
	local ok, g = pcall(function()
		return gethui and gethui()
	end)
	if ok and g then return g end
	local ok2, c = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok2 and c then return c end
	return lp:WaitForChild("PlayerGui")
end
local hostGui = rootGui()
pcall(function()
	local o = hostGui:FindFirstChild("ClaudeBrowser")
	if o then o:Destroy() end
end)
local gui = Instance.new("ScreenGui")
gui.Name = "ClaudeBrowser"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not pcall(function()
	gui.Parent = hostGui
end) then
	gui.Parent = lp:WaitForChild("PlayerGui")
end

----------------------------------------------------------------- datos guardados
local SAVE = "ClaudeBrowser.json"
local data = {
	bookmarks = {}, history = {}, darkPage = false, geminiKey = "",
	translate = false, trLang = "es",
}
pcall(function()
	if isfile and isfile(SAVE) then
		local d = HttpService:JSONDecode(readfile(SAVE))
		if type(d) == "table" then
			data.bookmarks = d.bookmarks or {}
			data.history = d.history or {}
			data.darkPage = d.darkPage == true
			data.geminiKey = type(d.geminiKey) == "string" and d.geminiKey or ""
			data.translate = d.translate == true
			data.trLang = type(d.trLang) == "string" and d.trLang or "es"
		end
	end
end)
local function save()
	pcall(function()
		if writefile then writefile(SAVE, HttpService:JSONEncode(data)) end
	end)
end

local function langName(id)
	for _, L in ipairs(TR_LANGS) do
		if L.id == id then return L.name end
	end
	return id
end
local function cycleLang()
	local i = 1
	for n, L in ipairs(TR_LANGS) do
		if L.id == data.trLang then i = n break end
	end
	data.trLang = TR_LANGS[(i % #TR_LANGS) + 1].id
end

----------------------------------------------------------------- colores
local C = {
	strip = Color3.fromRGB(32, 33, 36), bar = Color3.fromRGB(53, 54, 58),
	omni = Color3.fromRGB(32, 33, 36), text = Color3.fromRGB(232, 234, 237),
	dim = Color3.fromRGB(154, 160, 166), blue = Color3.fromRGB(138, 180, 248),
	hover = Color3.fromRGB(78, 80, 85), red = Color3.fromRGB(232, 80, 70),
	orange = Color3.fromRGB(217, 119, 87),
}
local PAGE = {
	light = {
		bg = Color3.fromRGB(255, 255, 255), text = Color3.fromRGB(32, 33, 36), dim = Color3.fromRGB(95, 99, 104),
		link = Color3.fromRGB(26, 13, 171), code = Color3.fromRGB(241, 243, 244), line = Color3.fromRGB(218, 220, 224),
	},
	dark = {
		bg = Color3.fromRGB(32, 33, 36), text = Color3.fromRGB(232, 234, 237), dim = Color3.fromRGB(154, 160, 166),
		link = Color3.fromRGB(138, 180, 248), code = Color3.fromRGB(48, 49, 52), line = Color3.fromRGB(95, 99, 104),
	},
}
local function P()
	return data.darkPage and PAGE.dark or PAGE.light
end

----------------------------------------------------------------- UI helpers
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then o.Parent = parent end
	return o
end
local function round(o, r)
	new("UICorner", {CornerRadius = UDim.new(0, r)}, o)
	return o
end
-- Esquinas grandes de la ventana: se guardan para poder quitarlas al maximizar
C.ui = {rad = 10, corners = {}}
C.ui.bigCorner = function(o)
	local u = new("UICorner", {CornerRadius = UDim.new(0, C.ui.rad)}, o)
	C.ui.corners[#C.ui.corners + 1] = u
	return u
end
local function pad(o, l, t, r, b)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
		PaddingRight = UDim.new(0, r or l or 0), PaddingBottom = UDim.new(0, b or t or 0),
	}, o)
end
local function hoverFx(b, normalT, hoverT, hoverColor)
	b.MouseEnter:Connect(function()
		if hoverColor then b.BackgroundColor3 = hoverColor end
		b.BackgroundTransparency = hoverT
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundTransparency = normalT
	end)
end
local function iconBtn(txt, w, parent)
	local b = new("TextButton", {
		Size = UDim2.new(0, w, 0, w), BackgroundColor3 = C.hover, BackgroundTransparency = 1,
		Text = txt, TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 17, AutoButtonColor = false,
	}, parent)
	round(b, w / 2)
	hoverFx(b, 1, 0.3)
	return b
end
local function cut(s, n)
	s = tostring(s or "")
	local l = utf8.len(s)
	if l and l > n then
		return s:sub(1, (utf8.offset(s, n + 1) or (#s + 1)) - 1) .. "…"
	end
	return s
end
local function hostOf(url)
	local h = (url or ""):match("^%a+://([^/]+)") or url or ""
	return (h:gsub("^www%.", ""))
end
local function hue(s)
	local h = 0
	for i = 1, #s do
		h = (h * 31 + s:byte(i)) % 360
	end
	return Color3.fromHSV(h / 360, 0.55, 0.78)
end
local function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function makeDraggable(handle, target, canDrag)
	local st = {moved = false}
	local dragging, startIn, startPos = false, nil, nil
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if canDrag and not canDrag() then return end
			dragging, st.moved = true, false
			startIn, startPos = i.Position, target.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startIn
			if d.Magnitude > 6 then st.moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	return st
end

----------------------------------------------------------------- red
local reqFn = (syn and syn.request) or (http and http.request) or http_request or request
local UA = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36"
local DESK = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
local resolve -- forward decl (definido más abajo; fetch lo usa en redirects)

local function fetch(url, opts)
	opts = opts or {}
	local method = opts.method or "GET"
	local headers = {["User-Agent"] = opts.desktop and DESK or UA, ["Accept-Language"] = "es-ES,es;q=0.9,en;q=0.8"}
	for k, v in pairs(opts.headers or {}) do
		headers[k] = v
	end
	local maxHop = opts.maxRedirects or 8
	local current = url
	for hop = 1, maxHop do
		if reqFn then
			local ok, res = pcall(reqFn, {Url = current, Method = method, Headers = headers, Body = opts.body})
			if ok and type(res) == "table" and type(res.Body) == "string" then
				local code = res.StatusCode or 200
				local loc = nil
				if type(res.Headers) == "table" then
					loc = res.Headers.Location or res.Headers.location or res.Headers.LOCATION
					if not loc then
						for hk, hv in pairs(res.Headers) do
							if type(hk) == "string" and hk:lower() == "location" then loc = hv break end
						end
					end
				end
				if (code == 301 or code == 302 or code == 303 or code == 307 or code == 308) and loc and hop < maxHop then
					current = resolve(current, tostring(loc)) or tostring(loc)
					method = "GET"
					opts.body = nil
				else
					return code, res.Body, current
				end
			else
				break
			end
		else
			break
		end
	end
	if method == "GET" then
		local ok, body = pcall(function()
			return game:HttpGet(current)
		end)
		if ok and type(body) == "string" then return 200, body, current end
		return nil, tostring(body), current
	end
	return nil, "tu ejecutor no tiene función request", current
end

local function urlencode(s)
	return (tostring(s):gsub("[^%w%-_%.~]", function(c)
		return string.format("%%%02X", c:byte())
	end))
end
local function urldecode(s)
	s = s:gsub("+", " ")
	return (s:gsub("%%(%x%x)", function(h)
		return string.char(tonumber(h, 16))
	end))
end

----------------------------------------------------------------- entidades y URL
local ENT = {
	amp = "&", lt = "<", gt = ">", quot = '"', apos = "'", nbsp = " ", mdash = "—", ndash = "–", hellip = "…",
	copy = "©", reg = "®", laquo = "«", raquo = "»", lsquo = "'", rsquo = "'", ldquo = "“", rdquo = "”", middot = "·",
	bull = "•", euro = "€", times = "×", deg = "°", trade = "™", iexcl = "¡", iquest = "¿",
	aacute = "á", eacute = "é", iacute = "í", oacute = "ó", uacute = "ú", ntilde = "ñ", Ntilde = "Ñ",
	Aacute = "Á", Eacute = "É", Iacute = "Í", Oacute = "Ó", Uacute = "Ú", uuml = "ü", ccedil = "ç",
	agrave = "à", egrave = "è",
}
local function codepoint(n)
	if n == 160 then return " " end
	if n and n > 31 and n < 0x10FFFF then
		local ok, c = pcall(utf8.char, n)
		if ok then return c end
	end
	return ""
end
local function decode(s)
	if not s:find("&", 1, true) then return s end
	s = s:gsub("&#[xX](%x+);", function(h) return codepoint(tonumber(h, 16)) end)
	s = s:gsub("&#(%d+);", function(d) return codepoint(tonumber(d)) end)
	s = s:gsub("&(%a+);", function(n) return ENT[n] or ("&" .. n .. ";") end)
	return s
end

resolve = function(base, href)
	if not href or href == "" then return nil end
	local h = decode(href):match("^%s*(.-)%s*$")
	local low = h:lower()
	if h == "" or h:sub(1, 1) == "#" or low:find("^javascript:") or low:find("^mailto:") or low:find("^tel:") or low:find("^data:") then
		return nil
	end
	if h:find("uddg=", 1, true) then
		local enc = h:match("uddg=([^&]+)")
		if enc then return urldecode(enc) end
	end
	if h:match("^https?://") then return h end
	local scheme = (base or ""):match("^(https?):") or "https"
	if h:match("^//") then return scheme .. ":" .. h end
	base = (base or ""):gsub("#.*$", "")
	local origin = base:match("^(https?://[^/?]+)")
	if not origin then return nil end
	if h:sub(1, 1) == "/" then return origin .. h end
	if h:sub(1, 1) == "?" then return (base:gsub("%?.*$", "")) .. h end
	local b2 = base:gsub("%?.*$", "")
	if b2:match("^https?://[^/]+$") then b2 = b2 .. "/" end
	local dir = b2:match("^(.*/)") or (origin .. "/")
	while true do
		if h:sub(1, 3) == "../" then
			h = h:sub(4)
			local up = dir:match("^(https?://.+/)[^/]+/$")
			if up and #up > #origin then dir = up end
		elseif h:sub(1, 2) == "./" then
			h = h:sub(3)
		else
			break
		end
	end
	return dir .. h
end

local function toURL(input)
	input = (input or ""):match("^%s*(.-)%s*$")
	if input == "" then return nil end
	if input:match("^about:") or input:match("^view%-source:") then return input end
	if input:match("^https?://") then return input end
	if not input:find("%s") and input:find("[%w]%.[%a]") then return "https://" .. input end
	return "https://html.duckduckgo.com/html/?q=" .. urlencode(input)
end

----------------------------------------------------------------- Motor JavaScript (módulo único desde tu raw)
C.jsx = {
	URL    = "https://raw.githubusercontent.com/hernapepellote2011-star/Test-navegator/refs/heads/main/complements%20interpreter%20modules%20lua%2Cjavascript....js",
	status = "cargando…",
	ready  = false,
	J      = nil,
}

task.spawn(function()
	local X = C.jsx
	local ok, err = pcall(function()
		local function httpGetFn(u)
			local code, body = fetch(u, {desktop = true})
			if code == 200 and type(body) == "string" then return body end
			error("HTTP " .. tostring(code) .. " " .. tostring(body), 0)
		end
		local lsf = loadstring or load
		if not lsf then error("tu ejecutor no tiene loadstring", 0) end

		local src = httpGetFn(X.URL)
		local fn, e = lsf(src, "=js-interpreter")
		if not fn then error("js-interpreter: " .. tostring(e), 0) end

		local J = fn()
		if type(J) ~= "table" or type(J.run) ~= "function" then
			error("El módulo no devolvió un intérprete válido", 0)
		end

		X.J = J
		X.ready = true
		X.status = "cargado (módulo completo)"
	end)
	if not ok then
		X.ready = false
		X.status = "ERROR: " .. tostring(err)
	end
end)

----------------------------------------------------------------- IMÁGENES
C.ui.getAsset = getcustomasset or getsynasset or (syn and syn.getcustomasset)
local canImg = (writefile and C.ui.getAsset) and true or false
local assetCache, pending, imgQueue = {}, {}, {}
local imgActive, MAX_ACTIVE = 0, 4          -- menos concurrentes = más estable
C.ui.imgFail = {} -- url -> {time = os.clock(), tries = n}

-- base64 -> bytes (para <img src="data:image/png;base64,...">)
C.ui.b64 = function(s)
	local B = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local map = {}
	for i = 1, 64 do map[B:byte(i)] = i - 1 end
	local out, n, buf, bits = {}, 0, 0, 0
	for i = 1, #s do
		local v = map[s:byte(i)]
		if v then
			buf = buf * 64 + v
			bits = bits + 6
			if bits >= 8 then
				bits = bits - 8
				local p2 = 2 ^ bits
				local byte = math.floor(buf / p2)
				buf = buf % p2
				n = n + 1
				out[n] = string.char(byte)
			end
		end
	end
	return table.concat(out)
end

local function pngSize(b)
	if #b < 24 then return end
	local ok, w, h = pcall(string.unpack, ">I4I4", b, 17)
	if ok then return w, h end
end
local function jpgSize(b)
	local i, n = 3, #b
	while i < n - 9 do
		if b:byte(i) ~= 0xFF then
			i += 1
		else
			local m = b:byte(i + 1)
			if m == 0xFF then
				i += 1
			elseif m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
				local ok, h, w = pcall(string.unpack, ">I2I2", b, i + 5)
				if ok then return w, h end
				return
			elseif m == 0xD8 or m == 0x01 or (m >= 0xD0 and m <= 0xD7) then
				i += 2
			else
				local ok, len = pcall(string.unpack, ">I2", b, i + 2)
				if not ok or len < 2 then return end
				i += 2 + len
			end
		end
	end
end

-- Descarga una imagen y la deja como PNG/JPG (Roblox solo lee esos dos).
-- Orden: data: URI → directa → varios proxies de conversión (más reintentos).
local function fetchImageBody(url, referer)
	local function sniff(code, body)
		if code and type(body) == "string" and #body > 60 and #body < 9000000 then
			if body:sub(1, 4) == "\137PNG" then return body, "png" end
			if body:sub(1, 2) == "\255\216" then return body, "jpg" end
			if body:find("JFIF", 1, true) or body:find("Exif", 1, true) then
				return body, "jpg"
			end
		end
	end
	if url:sub(1, 5) == "data:" then
		local b64 = url:match("^data:image/[%w%+%.%-]+;base64,(.*)$")
		if b64 and #b64 < 700000 then
			return sniff(200, C.ui.b64(b64))
		end
		return
	end
	url = url:gsub(" ", "%%20")
	local hdr = {
		Accept = "image/png,image/jpeg,image/webp,image/*;q=0.8,*/*;q=0.5",
		["Accept-Language"] = "es-ES,es;q=0.9,en;q=0.8",
	}
	if type(referer) == "string" then
		local origin = referer:match("^(https?://[^/]+)")
		if origin then
			hdr.Referer = origin .. "/"
			hdr.Origin = origin
		end
	end
	-- 1) Intento directo
	local code, body = fetch(url, {desktop = true, headers = hdr})
	local b, e = sniff(code, body)
	if b then return b, e end
	if not url:find("^https?://") then return end
	if url:find("wsrv.nl", 1, true) or url:find("weserv.nl", 1, true) or url:find("images.weserv.nl", 1, true) then
		return
	end
	local eu = urlencode(url)
	-- 2) Lista ampliada de proxies
	local proxies = {
		"https://wsrv.nl/?url=" .. eu .. "&output=png&w=900",
		"https://images.weserv.nl/?url=" .. eu .. "&output=png&w=900",
		"https://wsrv.nl/?url=" .. eu .. "&output=jpg&w=900&q=85",
		"https://images.weserv.nl/?url=" .. eu .. "&output=jpg&w=900&q=85",
		"https://cdn.statically.io/img/" .. (url:match("^https?://(.+)") or url),
	}
	for _, p in ipairs(proxies) do
		local c2, b2 = fetch(p, {desktop = true, headers = {Accept = "image/*"}})
		local bb, ee = sniff(c2, b2)
		if bb then return bb, ee end
		task.wait(0.08)
	end
end

local pump
pump = function()
	while imgActive < MAX_ACTIVE and #imgQueue > 0 do
		local job = table.remove(imgQueue, 1)
		-- cada callback decide por sí mismo si ya quedó obsoleto (antes un callback viejo
		-- mataba también a los de la página nueva y las imágenes se quedaban sin cargar)
		local anyLive = false
		for _, e in ipairs(job.cbs) do
			if not (e.stale and e.stale()) then anyLive = true break end
		end
		if not anyLive then
			pending[job.url] = nil
			for _, e in ipairs(job.cbs) do pcall(e.cb, nil) end
		else
			imgActive += 1
			task.spawn(function()
				local okRun = pcall(function()
					local body, ext = fetchImageBody(job.url, job.referer)
					if not body then
						task.wait(0.5)
						body, ext = fetchImageBody(job.url, job.referer) -- un segundo intento
					end
					if not body then
						local prev = C.ui.imgFail[job.url]
						C.ui.imgFail[job.url] = {time = os.clock(), tries = (prev and prev.tries or 0) + 1}
						return
					end
					local w, h
					if ext == "png" then w, h = pngSize(body) else w, h = jpgSize(body) end
					local fname = "cb_" .. HttpService:GenerateGUID(false) .. "." .. ext
					writefile(fname, body)
					local asset
					for _ = 1, 8 do
						local okA, a = pcall(C.ui.getAsset, fname)
						if okA and type(a) == "string" and a ~= "" then asset = a break end
						task.wait(0.2)
					end
					if not asset then
						local prev = C.ui.imgFail[job.url]
						C.ui.imgFail[job.url] = {time = os.clock(), tries = (prev and prev.tries or 0) + 1}
						return
					end
					assetCache[job.url] = {asset = asset, w = w, h = h}
				end)
				if not okRun and not assetCache[job.url] then
					local prev = C.ui.imgFail[job.url]
					C.ui.imgFail[job.url] = {time = os.clock(), tries = (prev and prev.tries or 0) + 1}
				end
				imgActive -= 1
				pending[job.url] = nil
				local c = assetCache[job.url]
				if c then C.ui.imgFail[job.url] = nil end
				for _, e in ipairs(job.cbs) do
					if e.stale and e.stale() then pcall(e.cb, nil) else pcall(e.cb, c) end
				end
				pump()
			end)
		end
	end
end

local function getImage(url, cb, stale, referer, force)
	if not canImg or not url then
		cb(nil)
		return
	end
	local c = assetCache[url]
	if c then
		cb(c)
		return
	end
	local fail = C.ui.imgFail[url]
	if fail and not force then
		local elapsed = os.clock() - (fail.time or 0)
		local cooldown = math.min(6 + (fail.tries or 1) * 6, 40)
		if elapsed < cooldown then
			cb(nil)
			return
		end
	end
	local job = pending[url]
	if job then
		job.cbs[#job.cbs + 1] = {cb = cb, stale = stale}
		return
	end
	job = {url = url, cbs = {{cb = cb, stale = stale}}, referer = referer}
	pending[url] = job
	imgQueue[#imgQueue + 1] = job
	pump()
end

local favCache = {}
local function getFavicon(host, cb)
	if favCache[host] then cb(favCache[host]) return end
	if host == "" then return end
	getImage("https://www.google.com/s2/favicons?domain=" .. host .. "&sz=64", function(c)
		if c then favCache[host] = c.asset cb(c.asset) end
	end)
end

local function sizeBox(box, c, maxW, maxH)
	local w, h = c and c.w, c and c.h
	local sc = box:FindFirstChildOfClass("UISizeConstraint")
	if w and h and w > 0 and h > 0 then
		if w <= 3 or h <= 3 then box:Destroy() return false end
		local dw = math.min(w, maxW)
		local dh = dw * h / w
		if dh > maxH then
			dh = maxH
			dw = dh * w / h
		end
		dw, dh = math.max(8, math.floor(dw)), math.max(8, math.floor(dh))
		-- Ancho fijo (no estira toda la columna) para respetar proporción y posición
		box.Size = UDim2.fromOffset(dw, dh)
		if sc then sc.MaxSize = Vector2.new(dw, dh) end
	else
		box.Size = UDim2.new(1, 0, 0, math.min(200, maxH))
		if sc then sc.MaxSize = Vector2.new(maxW, math.min(200, maxH)) end
	end
	return true
end

----------------------------------------------------------------- analizador HTML
local function stripTag(s, tag)
	local low = s:lower()
	local out, pos = {}, 1
	while true do
		local a = low:find("<" .. tag .. "[%s>/]", pos)
		if not a then break end
		local _, e = low:find("</" .. tag .. ">", a, true)
		out[#out + 1] = s:sub(pos, a - 1)
		if not e then pos = #s + 1 break end
		pos = e + 1
	end
	out[#out + 1] = s:sub(pos)
	return table.concat(out)
end

local function getAttr(attrs, name)
	if not attrs then return nil end
	attrs = " " .. attrs
	for _, nm0 in ipairs({name, name:upper()}) do
		local nm = nm0:gsub("%p", "%%%0") -- escapar "-" y otros símbolos (antes data-src nunca coincidía)
		local v = attrs:match("%s" .. nm .. '%s*=%s*"([^"]*)"')
			or attrs:match("%s" .. nm .. "%s*=%s*'([^']*)'")
			or attrs:match("%s" .. nm .. "%s*=%s*([^%s\"'>]+)")
		if v then return v end
	end
	return nil
end

local function chunkWord(w)
	local n = utf8.len(w)
	if not n or n <= 40 then return {w} end
	local out, i = {}, 1
	while i <= n do
		local a = utf8.offset(w, i)
		local b = (utf8.offset(w, i + 40) or (#w + 1)) - 1
		out[#out + 1] = w:sub(a, b)
		i += 40
	end
	return out
end

local MAXW = 3500
local BLOCKT = {}
for w in ("p div section article header footer main nav aside form table tr ul ol li dl dt dd h1 h2 h3 h4 h5 h6 blockquote pre figure figcaption center address tbody thead tfoot details summary fieldset body html caption hgroup"):gmatch("%S+") do
	BLOCKT[w] = true
end

local function numAttr(v)
	return v and tonumber(v:match("^%s*(%d+)")) or nil
end

----------------------------------------------------------------- Motor JavaScript (subconjunto ES5+ en Luau)
-- Lexer + parser + evaluador + stdlib + DOM virtual.
-- No es V8: sin JIT, sin módulos ES6 completos, sin Web APIs avanzadas.
-- Sí ejecuta scripts inline típicos: variables, funciones, objetos, arrays,
-- if/for/while, document.write, location, querySelector básico, JSON, Math, etc.

local JS_OP_LIMIT = 80000
local JS_MAX_SCRIPT = 120000
local JS_MAX_SCRIPTS = 25

local function jsIsIdentStart(c)
	return c:match("[%a_$]") ~= nil
end
local function jsIsIdent(c)
	return c:match("[%w_$]") ~= nil
end

local JS_KEYWORDS = {
	["var"]=true,["let"]=true,["const"]=true,["function"]=true,["return"]=true,
	["if"]=true,["else"]=true,["while"]=true,["for"]=true,["do"]=true,
	["break"]=true,["continue"]=true,["true"]=true,["false"]=true,["null"]=true,
	["undefined"]=true,["typeof"]=true,["new"]=true,["this"]=true,
	["try"]=true,["catch"]=true,["finally"]=true,["throw"]=true,
	["switch"]=true,["case"]=true,["default"]=true,["in"]=true,["of"]=true,
	["instanceof"]=true,["void"]=true,["delete"]=true,["with"]=true,
}

local function jsTokenize(src)
	local tokens, i, n = {}, 1, #src
	local function peek(k) return src:sub(i+(k or 0), i+(k or 0)) end
	local function adv(k) i = i + (k or 1) end
	while i <= n do
		local c = peek()
		if c:match("%s") then
			adv()
		elseif c == "/" and peek(1) == "/" then
			adv(2)
			while i <= n and peek() ~= "\n" do adv() end
		elseif c == "/" and peek(1) == "*" then
			adv(2)
			while i <= n and not (peek() == "*" and peek(1) == "/") do adv() end
			adv(2)
		elseif c == '"' or c == "'" or c == "`" then
			local q, j, buf = c, i + 1, {}
			while j <= n do
				local ch = src:sub(j, j)
				if ch == "\\" then
					local nx = src:sub(j+1, j+1)
					local map = {n="\n",t="\t",r="\r",["\\"]="\\",["'"]="'",['"']='"',["`"]="`",["0"]="\0",["/"]="/"}
					if nx == "u" then
						local hex = src:sub(j+2, j+5)
						local code = tonumber(hex, 16)
						if code then buf[#buf+1] = (code < 128 and string.char(code)) or "?" ; j = j + 6
						else buf[#buf+1] = nx ; j = j + 2 end
					elseif nx == "x" then
						local hex = src:sub(j+2, j+3)
						local code = tonumber(hex, 16)
						if code then buf[#buf+1] = string.char(code) ; j = j + 4
						else buf[#buf+1] = nx ; j = j + 2 end
					else
						buf[#buf+1] = map[nx] or nx
						j = j + 2
					end
				elseif ch == q then
					j = j + 1
					break
				else
					buf[#buf+1] = ch
					j = j + 1
				end
			end
			tokens[#tokens+1] = {t="string", v=table.concat(buf)}
			i = j
		elseif c:match("%d") or (c == "." and peek(1):match("%d")) then
			local j = i
			while src:sub(j,j):match("[%d%.]") do j = j + 1 end
			if src:sub(j,j):match("[eE]") then
				j = j + 1
				if src:sub(j,j):match("[+-]") then j = j + 1 end
				while src:sub(j,j):match("%d") do j = j + 1 end
			end
			tokens[#tokens+1] = {t="number", v=tonumber(src:sub(i, j-1)) or 0}
			i = j
		elseif jsIsIdentStart(c) then
			local j = i + 1
			while j <= n and jsIsIdent(src:sub(j,j)) do j = j + 1 end
			local w = src:sub(i, j-1)
			if w == "true" or w == "false" then
				tokens[#tokens+1] = {t="bool", v=(w=="true")}
			elseif w == "null" then
				tokens[#tokens+1] = {t="null", v=nil}
			elseif w == "undefined" then
				tokens[#tokens+1] = {t="undefined", v=nil}
			elseif JS_KEYWORDS[w] then
				tokens[#tokens+1] = {t=w, v=w}
			else
				tokens[#tokens+1] = {t="ident", v=w}
			end
			i = j
		else
			-- operators (multi-char first)
			local two = src:sub(i, i+1)
			local three = src:sub(i, i+2)
			if three == "===" or three == "!==" or three == ">>>" then
				tokens[#tokens+1] = {t="op", v=three} ; i = i + 3
			elseif two == "==" or two == "!=" or two == "<=" or two == ">=" or two == "&&" or two == "||"
				or two == "++" or two == "--" or two == "+=" or two == "-=" or two == "*=" or two == "/="
				or two == "%=" or two == "<<" or two == ">>" or two == "=>" then
				tokens[#tokens+1] = {t="op", v=two} ; i = i + 2
			else
				tokens[#tokens+1] = {t="op", v=c} ; i = i + 1
			end
		end
	end
	tokens[#tokens+1] = {t="eof", v=""}
	return tokens
end

-- Parser
local function jsParse(tokens)
	local p = 1
	local function cur() return tokens[p] or {t="eof"} end
	local function at(t, v)
		local c = cur()
		if c.t == t and (v == nil or c.v == v) then return true end
		return false
	end
	local function atOp(v) return at("op", v) end
	local function eat(t, v)
		local c = cur()
		if c.t ~= t or (v ~= nil and c.v ~= v) then
			error("JS parse: expected "..tostring(t)..(v and (" "..v) or "").." got "..tostring(c.t).." "..tostring(c.v), 0)
		end
		p = p + 1
		return c
	end
	local function tryEat(t, v)
		if at(t, v) then p = p + 1 return true end
		return false
	end
	local function tryOp(v)
		if atOp(v) then p = p + 1 return true end
		return false
	end

	local parseExpr, parseStmt, parseBlock, parsePrimary, parseAssign

	parsePrimary = function()
		local c = cur()
		if c.t == "number" or c.t == "string" or c.t == "bool" then
			p = p + 1
			return {k="lit", v=c.v}
		end
		if c.t == "null" then p = p + 1 return {k="lit", v=nil} end
		if c.t == "undefined" then p = p + 1 return {k="undef"} end
		if c.t == "this" then p = p + 1 return {k="this"} end
		if c.t == "ident" then
			p = p + 1
			return {k="id", name=c.v}
		end
		if tryOp("(") then
			local e = parseExpr()
			eat("op", ")")
			return e
		end
		-- Arrays
		if atOp("[") then
			p = p + 1
			local els = {}
			while not atOp("]") and not at("eof") do
				if atOp(",") then
					els[#els+1] = {k="undef"}
					p = p + 1
				else
					els[#els+1] = parseAssign()
					if not tryOp(",") then break end
				end
			end
			eat("op", "]")
			return {k="arr", els=els}
		end
		-- Objects
		if atOp("{") then
			p = p + 1
			local props = {}
			while not atOp("}") and not at("eof") do
				local key
				if at("ident") or at("string") or at("number") then
					key = cur().v
					p = p + 1
				else break end
				if not tryOp(":") then break end
				props[#props+1] = {key=tostring(key), val=parseAssign()}
				if not tryOp(",") then break end
			end
			eat("op", "}")
			return {k="obj", props=props}
		end
		-- function expr
		if at("function") then
			p = p + 1
			local name = nil
			if at("ident") then name = cur().v ; p = p + 1 end
			eat("op", "(")
			local params = {}
			while not atOp(")") and not at("eof") do
				if at("ident") then params[#params+1] = cur().v ; p = p + 1 end
				if not tryOp(",") then break end
			end
			eat("op", ")")
			local body = parseBlock()
			return {k="fn", name=name, params=params, body=body}
		end
		error("JS parse: unexpected token "..tostring(c.t).." "..tostring(c.v), 0)
	end

	local function parseMember()
		local e = parsePrimary()
		while true do
			if tryOp(".") then
				local name = eat("ident").v
				e = {k="member", obj=e, prop=name}
			elseif tryOp("[") then
				local idx = parseExpr()
				eat("op", "]")
				e = {k="index", obj=e, idx=idx}
			elseif tryOp("(") then
				local args = {}
				if not atOp(")") then
					repeat
						args[#args+1] = parseAssign()
					until not tryOp(",")
				end
				eat("op", ")")
				e = {k="call", callee=e, args=args}
			else
				break
			end
		end
		return e
	end

	local function parseUnary()
		if tryOp("!") or tryOp("-") or tryOp("+") or tryOp("~") then
			local op = tokens[p-1].v
			return {k="unary", op=op, arg=parseUnary()}
		end
		if at("typeof") then
			p = p + 1
			return {k="unary", op="typeof", arg=parseUnary()}
		end
		if at("void") then
			p = p + 1
			return {k="unary", op="void", arg=parseUnary()}
		end
		if at("new") then
			p = p + 1
			local callee = parseMember()
			return {k="new", callee=callee}
		end
		if tryOp("++") or tryOp("--") then
			local op = tokens[p-1].v
			return {k="pre", op=op, arg=parseUnary()}
		end
		local e = parseMember()
		if tryOp("++") or tryOp("--") then
			local op = tokens[p-1].v
			return {k="post", op=op, arg=e}
		end
		return e
	end

	local function parseBinary(precs, nextFn)
		return function()
			local left = nextFn()
			while true do
				local c = cur()
				if c.t ~= "op" or not precs[c.v] then break end
				local op = c.v
				p = p + 1
				local right = nextFn()
				left = {k="bin", op=op, left=left, right=right}
			end
			return left
		end
	end

	local parseMul = parseBinary({["*"]=true,["/"]=true,["%"]=true}, parseUnary)
	local parseAdd = parseBinary({["+"]=true,["-"]=true}, parseMul)
	local parseShift = parseBinary({["<<"]=true,[">>"]=true,[">>>"]=true}, parseAdd)
	local parseCmp = parseBinary({["<"]=true,[">"]=true,["<="]=true,[">="]=true,["in"]=true,["instanceof"]=true}, parseShift)
	local parseEq = parseBinary({["=="]=true,["!="]=true,["==="]=true,["!=="]=true}, parseCmp)

	local function parseAnd()
		local left = parseEq()
		while tryOp("&&") do
			left = {k="and", left=left, right=parseEq()}
		end
		return left
	end
	local function parseOr()
		local left = parseAnd()
		while tryOp("||") do
			left = {k="or", left=left, right=parseAnd()}
		end
		return left
	end
	local function parseCond()
		local c = parseOr()
		if tryOp("?") then
			local a = parseAssign()
			eat("op", ":")
			local b = parseAssign()
			return {k="cond", c=c, a=a, b=b}
		end
		return c
	end

	parseAssign = function()
		local left = parseCond()
		local c = cur()
		if c.t == "op" and (c.v == "=" or c.v == "+=" or c.v == "-=" or c.v == "*=" or c.v == "/=" or c.v == "%=") then
			local op = c.v
			p = p + 1
			local right = parseAssign()
			return {k="assign", op=op, left=left, right=right}
		end
		-- arrow function: (a,b) => expr  or  ident => expr
		if tryOp("=>") then
			-- left should be id or a call-like paren group - simplified: treat as fn with params from left
			local params = {}
			if left.k == "id" then params = {left.name}
			elseif left.k == "arr" then -- unlikely
			end
			-- if we had (a,b) it was parsed as... hard. skip complex arrows.
			local body = parseAssign()
			return {k="fn", name=nil, params=params, body={k="block", body={{k="return", expr=body}}}, arrow=true}
		end
		return left
	end

	parseExpr = function()
		local e = parseAssign()
		while tryOp(",") do
			e = {k="seq", left=e, right=parseAssign()}
		end
		return e
	end

	parseBlock = function()
		eat("op", "{")
		local body = {}
		while not atOp("}") and not at("eof") do
			body[#body+1] = parseStmt()
		end
		eat("op", "}")
		return {k="block", body=body}
	end

	parseStmt = function()
		if atOp(";") then p = p + 1 return {k="empty"} end
		if atOp("{") then return parseBlock() end
		if at("var") or at("let") or at("const") then
			p = p + 1
			local decls = {}
			repeat
				local name = eat("ident").v
				local init = nil
				if tryOp("=") then init = parseAssign() end
				decls[#decls+1] = {name=name, init=init}
			until not tryOp(",")
			tryOp(";")
			return {k="var", decls=decls}
		end
		if at("function") then
			p = p + 1
			local name = eat("ident").v
			eat("op", "(")
			local params = {}
			while not atOp(")") and not at("eof") do
				if at("ident") then params[#params+1] = cur().v ; p = p + 1 end
				if not tryOp(",") then break end
			end
			eat("op", ")")
			local body = parseBlock()
			return {k="fndecl", name=name, params=params, body=body}
		end
		if at("if") then
			p = p + 1
			eat("op", "(")
			local cond = parseExpr()
			eat("op", ")")
			local thenS = parseStmt()
			local elseS = nil
			if at("else") then p = p + 1 elseS = parseStmt() end
			return {k="if", cond=cond, thenS=thenS, elseS=elseS}
		end
		if at("while") then
			p = p + 1
			eat("op", "(")
			local cond = parseExpr()
			eat("op", ")")
			return {k="while", cond=cond, body=parseStmt()}
		end
		if at("do") then
			p = p + 1
			local body = parseStmt()
			eat("while")
			eat("op", "(")
			local cond = parseExpr()
			eat("op", ")")
			tryOp(";")
			return {k="dowhile", cond=cond, body=body}
		end
		if at("for") then
			p = p + 1
			eat("op", "(")
			local init, cond, step
			if at("var") or at("let") or at("const") then
				init = parseStmt()
			elseif atOp(";") then
				p = p + 1
				init = {k="empty"}
			else
				init = {k="expr", expr=parseExpr()}
				eat("op", ";")
			end
			if not atOp(";") then cond = parseExpr() end
			eat("op", ";")
			if not atOp(")") then step = parseExpr() end
			eat("op", ")")
			return {k="for", init=init, cond=cond, step=step, body=parseStmt()}
		end
		if at("return") then
			p = p + 1
			local expr = nil
			if not atOp(";") and not atOp("}") then expr = parseExpr() end
			tryOp(";")
			return {k="return", expr=expr}
		end
		if at("break") then p = p + 1 tryOp(";") return {k="break"} end
		if at("continue") then p = p + 1 tryOp(";") return {k="continue"} end
		if at("throw") then
			p = p + 1
			local expr = parseExpr()
			tryOp(";")
			return {k="throw", expr=expr}
		end
		if at("try") then
			p = p + 1
			local body = parseBlock()
			local catchName, catchBody, finallyBody
			if at("catch") then
				p = p + 1
				if tryOp("(") then
					if at("ident") then catchName = cur().v ; p = p + 1 end
					eat("op", ")")
				end
				catchBody = parseBlock()
			end
			if at("finally") then
				p = p + 1
				finallyBody = parseBlock()
			end
			return {k="try", body=body, catchName=catchName, catchBody=catchBody, finallyBody=finallyBody}
		end
		-- expression statement
		local e = parseExpr()
		tryOp(";")
		return {k="expr", expr=e}
	end

	local body = {}
	while not at("eof") do
		body[#body+1] = parseStmt()
	end
	return {k="program", body=body}
end

-- Runtime
local JS_UNDEF = {__js="undefined"}
local JS_NULL = nil

local function jsType(v)
	if v == JS_UNDEF or v == nil and false then return "undefined" end
	if v == nil then return "object" end -- null
	local t = type(v)
	if t == "table" then
		if v.__js == "undefined" then return "undefined" end
		if v.__fn then return "function" end
		return "object"
	end
	if t == "number" then return "number" end
	if t == "string" then return "string" end
	if t == "boolean" then return "boolean" end
	if t == "function" then return "function" end
	return "object"
end

local function jsTruthy(v)
	if v == nil or v == JS_UNDEF or v == false or v == 0 or v == "" then return false end
	return true
end

local function jsToNumber(v)
	if type(v) == "number" then return v end
	if v == nil or v == JS_UNDEF then return 0/0 end
	if type(v) == "boolean" then return v and 1 or 0 end
	if type(v) == "string" then return tonumber(v) or 0/0 end
	return 0/0
end

local function jsToString(v)
	if v == nil then return "null" end
	if v == JS_UNDEF then return "undefined" end
	if type(v) == "table" then
		if v.__fn then return "[Function]" end
		if v.__dom then return "[object HTMLElement]" end
		return "[object Object]"
	end
	return tostring(v)
end

local function jsToBool(v) return jsTruthy(v) end

local function jsNewEnv(parent)
	return {__parent = parent, __vars = {}}
end

local function jsEnvGet(env, name)
	local e = env
	while e do
		if e.__vars[name] ~= nil or (rawget(e.__vars, name) ~= nil) then
			return e.__vars[name]
		end
		-- use marker for defined undefined
		if e.__defined and e.__defined[name] then return e.__vars[name] end
		e = e.__parent
	end
	return JS_UNDEF
end

local function jsEnvHas(env, name)
	local e = env
	while e do
		if e.__defined and e.__defined[name] then return true, e end
		if rawget(e.__vars, name) ~= nil then return true, e end
		e = e.__parent
	end
	return false, nil
end

local function jsEnvSet(env, name, val)
	local has, e = jsEnvHas(env, name)
	if has and e then
		e.__vars[name] = val
		return
	end
	env.__vars[name] = val
	env.__defined = env.__defined or {}
	env.__defined[name] = true
end

local function jsEnvDecl(env, name, val)
	env.__vars[name] = val
	env.__defined = env.__defined or {}
	env.__defined[name] = true
end

local function jsMakeFn(params, body, closureEnv, name)
	return {
		__fn = true,
		params = params,
		body = body,
		env = closureEnv,
		name = name,
	}
end

local function jsGetProp(obj, key)
	if obj == nil or obj == JS_UNDEF then return JS_UNDEF end
	key = tostring(key)
	if type(obj) == "string" then
		if key == "length" then return #obj end
		local idx = tonumber(key)
		if idx and idx >= 0 and idx < #obj then return obj:sub(idx+1, idx+1) end
		return JS_UNDEF
	end
	if type(obj) ~= "table" then return JS_UNDEF end
	if obj.__dom and obj.props and obj.props[key] ~= nil then return obj.props[key] end
	local v = obj[key]
	if v == nil then return JS_UNDEF end
	return v
end

local function jsSetProp(obj, key, val, ctx)
	if obj == nil or obj == JS_UNDEF or type(obj) ~= "table" then return end
	key = tostring(key)
	if obj.__dom then
		obj.props = obj.props or {}
		obj.props[key] = val
		if key == "innerHTML" or key == "textContent" or key == "innerText" then
			obj._dirty = true
		end
		return
	end
	obj[key] = val
	-- location.href = "..." → redirección
	if ctx and key == "href" and obj == ctx.location and type(val) == "string" and val ~= "" then
		ctx.redirect = resolve(ctx.baseUrl or val, val) or val
	end
end

local function jsEval(node, env, ctx)
	ctx = ctx or {ops=0, this=nil, write=nil, redirect=nil, logs={}}
	ctx.ops = (ctx.ops or 0) + 1
	if ctx.ops > JS_OP_LIMIT then error("JS: límite de operaciones", 0) end
	if not node then return JS_UNDEF end
	local k = node.k

	if k == "lit" then return node.v end
	if k == "undef" then return JS_UNDEF end
	if k == "this" then return ctx.this end
	if k == "id" then return jsEnvGet(env, node.name) end
	if k == "arr" then
		local a = {}
		for i, el in ipairs(node.els) do a[i] = jsEval(el, env, ctx) end
		a.length = #a
		return a
	end
	if k == "obj" then
		local o = {}
		for _, pr in ipairs(node.props) do
			o[pr.key] = jsEval(pr.val, env, ctx)
		end
		return o
	end
	if k == "fn" then
		return jsMakeFn(node.params, node.body, env, node.name)
	end
	if k == "member" or k == "index" then
		local obj = jsEval(node.obj, env, ctx)
		local prop = (k == "member") and node.prop or jsEval(node.idx, env, ctx)
		return jsGetProp(obj, prop)
	end
	if k == "call" then
		local callee, thisObj
		if node.callee.k == "member" or node.callee.k == "index" then
			thisObj = jsEval(node.callee.obj, env, ctx)
			local prop = (node.callee.k == "member") and node.callee.prop or jsEval(node.callee.idx, env, ctx)
			callee = jsGetProp(thisObj, prop)
		else
			callee = jsEval(node.callee, env, ctx)
			thisObj = ctx.globalThis
		end
		local args = {}
		for i, a in ipairs(node.args) do args[i] = jsEval(a, env, ctx) end
		if type(callee) == "function" then
			return callee(thisObj, args, ctx)
		end
		if type(callee) == "table" and callee.__fn then
			local child = jsNewEnv(callee.env)
			for i, pname in ipairs(callee.params) do
				jsEnvDecl(child, pname, args[i] ~= nil and args[i] or JS_UNDEF)
			end
			jsEnvDecl(child, "arguments", args)
			local prev = ctx.this
			ctx.this = thisObj
			local ok, res = pcall(function()
				return jsExec(callee.body, child, ctx)
			end)
			ctx.this = prev
			if not ok then
				if type(res) == "table" and res.__ret then return res.v end
				error(res, 0)
			end
			if type(res) == "table" and res.__ret then return res.v end
			return JS_UNDEF
		end
		return JS_UNDEF
	end
	if k == "new" then
		local obj = {}
		local callee = node.callee
		-- new Foo() comes as call often - handle call form
		if callee.k == "call" then
			local ctor = jsEval(callee.callee, env, ctx)
			local args = {}
			for i, a in ipairs(callee.args) do args[i] = jsEval(a, env, ctx) end
			if type(ctor) == "function" then
				return ctor(obj, args, ctx) or obj
			end
			if type(ctor) == "table" and ctor.__fn then
				local child = jsNewEnv(ctor.env)
				jsEnvDecl(child, "this", obj) -- not standard but ok
				for i, pname in ipairs(ctor.params) do
					jsEnvDecl(child, pname, args[i] or JS_UNDEF)
				end
				local prev = ctx.this
				ctx.this = obj
				pcall(function() jsExec(ctor.body, child, ctx) end)
				ctx.this = prev
				return obj
			end
		else
			local ctor = jsEval(callee, env, ctx)
			if type(ctor) == "table" and ctor.__fn then
				local child = jsNewEnv(ctor.env)
				local prev = ctx.this
				ctx.this = obj
				pcall(function() jsExec(ctor.body, child, ctx) end)
				ctx.this = prev
			end
		end
		return obj
	end
	if k == "unary" then
		local a = jsEval(node.arg, env, ctx)
		if node.op == "!" then return not jsTruthy(a) end
		if node.op == "-" then return -jsToNumber(a) end
		if node.op == "+" then return jsToNumber(a) end
		if node.op == "~" then return bit32 and bit32.bnot(jsToNumber(a)) or 0 end
		if node.op == "typeof" then return jsType(a) end
		if node.op == "void" then return JS_UNDEF end
		return JS_UNDEF
	end
	if k == "bin" then
		local op = node.op
		if op == "&&" or op == "||" then -- shouldn't reach
		end
		local l = jsEval(node.left, env, ctx)
		local r = jsEval(node.right, env, ctx)
		if op == "+" then
			if type(l) == "string" or type(r) == "string" then
				return jsToString(l) .. jsToString(r)
			end
			return jsToNumber(l) + jsToNumber(r)
		end
		if op == "-" then return jsToNumber(l) - jsToNumber(r) end
		if op == "*" then return jsToNumber(l) * jsToNumber(r) end
		if op == "/" then return jsToNumber(l) / jsToNumber(r) end
		if op == "%" then return jsToNumber(l) % jsToNumber(r) end
		if op == "<" then return jsToNumber(l) < jsToNumber(r) end
		if op == ">" then return jsToNumber(l) > jsToNumber(r) end
		if op == "<=" then return jsToNumber(l) <= jsToNumber(r) end
		if op == ">=" then return jsToNumber(l) >= jsToNumber(r) end
		if op == "==" or op == "===" then return l == r end
		if op == "!=" or op == "!==" then return l ~= r end
		return JS_UNDEF
	end
	if k == "and" then
		local l = jsEval(node.left, env, ctx)
		if not jsTruthy(l) then return l end
		return jsEval(node.right, env, ctx)
	end
	if k == "or" then
		local l = jsEval(node.left, env, ctx)
		if jsTruthy(l) then return l end
		return jsEval(node.right, env, ctx)
	end
	if k == "cond" then
		if jsTruthy(jsEval(node.c, env, ctx)) then return jsEval(node.a, env, ctx) end
		return jsEval(node.b, env, ctx)
	end
	if k == "seq" then
		jsEval(node.left, env, ctx)
		return jsEval(node.right, env, ctx)
	end
	if k == "assign" then
		local right = jsEval(node.right, env, ctx)
		local left = node.left
		local val = right
		if node.op ~= "=" then
			local cur
			if left.k == "id" then cur = jsEnvGet(env, left.name)
			elseif left.k == "member" then cur = jsGetProp(jsEval(left.obj, env, ctx), left.prop)
			elseif left.k == "index" then cur = jsGetProp(jsEval(left.obj, env, ctx), jsEval(left.idx, env, ctx))
			else cur = JS_UNDEF end
			if node.op == "+=" then
				if type(cur) == "string" or type(right) == "string" then val = jsToString(cur)..jsToString(right)
				else val = jsToNumber(cur)+jsToNumber(right) end
			elseif node.op == "-=" then val = jsToNumber(cur)-jsToNumber(right)
			elseif node.op == "*=" then val = jsToNumber(cur)*jsToNumber(right)
			elseif node.op == "/=" then val = jsToNumber(cur)/jsToNumber(right)
			elseif node.op == "%=" then val = jsToNumber(cur)%jsToNumber(right)
			end
		end
		if left.k == "id" then jsEnvSet(env, left.name, val)
		elseif left.k == "member" then jsSetProp(jsEval(left.obj, env, ctx), left.prop, val, ctx)
		elseif left.k == "index" then jsSetProp(jsEval(left.obj, env, ctx), jsEval(left.idx, env, ctx), val, ctx)
		end
		return val
	end
	if k == "pre" or k == "post" then
		local left = node.arg
		local cur
		if left.k == "id" then cur = jsEnvGet(env, left.name)
		elseif left.k == "member" then cur = jsGetProp(jsEval(left.obj, env, ctx), left.prop)
		else cur = 0 end
		local n = jsToNumber(cur)
		local nv = (node.op == "++") and (n+1) or (n-1)
		if left.k == "id" then jsEnvSet(env, left.name, nv)
		elseif left.k == "member" then jsSetProp(jsEval(left.obj, env, ctx), left.prop, nv, ctx)
		end
		return (k == "pre") and nv or n
	end
	return JS_UNDEF
end

function jsExec(node, env, ctx)
	ctx = ctx or {ops=0}
	ctx.ops = (ctx.ops or 0) + 1
	if ctx.ops > JS_OP_LIMIT then error("JS: límite de operaciones", 0) end
	if not node then return JS_UNDEF end
	local k = node.k
	if k == "program" or k == "block" then
		local child = (k == "block") and jsNewEnv(env) or env
		if k == "block" then
			-- hoist function decls
			for _, st in ipairs(node.body) do
				if st.k == "fndecl" then
					jsEnvDecl(child, st.name, jsMakeFn(st.params, st.body, child, st.name))
				end
			end
		end
		local last = JS_UNDEF
		for _, st in ipairs(node.body) do
			last = jsExec(st, child, ctx)
			if type(last) == "table" and (last.__ret or last.__break or last.__continue) then return last end
		end
		return last
	end
	if k == "empty" then return JS_UNDEF end
	if k == "expr" then return jsEval(node.expr, env, ctx) end
	if k == "var" then
		for _, d in ipairs(node.decls) do
			local v = d.init and jsEval(d.init, env, ctx) or JS_UNDEF
			jsEnvDecl(env, d.name, v)
		end
		return JS_UNDEF
	end
	if k == "fndecl" then
		jsEnvDecl(env, node.name, jsMakeFn(node.params, node.body, env, node.name))
		return JS_UNDEF
	end
	if k == "if" then
		if jsTruthy(jsEval(node.cond, env, ctx)) then return jsExec(node.thenS, env, ctx) end
		if node.elseS then return jsExec(node.elseS, env, ctx) end
		return JS_UNDEF
	end
	if k == "while" then
		local guard = 0
		while jsTruthy(jsEval(node.cond, env, ctx)) do
			guard = guard + 1
			if guard > 10000 then error("JS: bucle infinito", 0) end
			local r = jsExec(node.body, env, ctx)
			if type(r) == "table" then
				if r.__ret then return r end
				if r.__break then break end
				if r.__continue then -- cont
				end
			end
		end
		return JS_UNDEF
	end
	if k == "dowhile" then
		local guard = 0
		repeat
			guard = guard + 1
			if guard > 10000 then error("JS: bucle infinito", 0) end
			local r = jsExec(node.body, env, ctx)
			if type(r) == "table" then
				if r.__ret then return r end
				if r.__break then break end
			end
		until not jsTruthy(jsEval(node.cond, env, ctx))
		return JS_UNDEF
	end
	if k == "for" then
		if node.init then jsExec(node.init, env, ctx) end
		local guard = 0
		while true do
			if node.cond and not jsTruthy(jsEval(node.cond, env, ctx)) then break end
			guard = guard + 1
			if guard > 10000 then error("JS: bucle infinito", 0) end
			local r = jsExec(node.body, env, ctx)
			if type(r) == "table" then
				if r.__ret then return r end
				if r.__break then break end
			end
			if node.step then jsEval(node.step, env, ctx) end
		end
		return JS_UNDEF
	end
	if k == "return" then
		local v = node.expr and jsEval(node.expr, env, ctx) or JS_UNDEF
		return {__ret=true, v=v}
	end
	if k == "break" then return {__break=true} end
	if k == "continue" then return {__continue=true} end
	if k == "throw" then
		error(jsToString(jsEval(node.expr, env, ctx)), 0)
	end
	if k == "try" then
		local ok, res = pcall(function() return jsExec(node.body, env, ctx) end)
		if not ok then
			if node.catchBody then
				local child = jsNewEnv(env)
				if node.catchName then jsEnvDecl(child, node.catchName, tostring(res)) end
				res = jsExec(node.catchBody, child, ctx)
			else
				error(res, 0)
			end
		end
		if node.finallyBody then jsExec(node.finallyBody, env, ctx) end
		return res
	end
	return JS_UNDEF
end

local function jsNative(fn)
	return function(thisObj, args, ctx)
		return fn(thisObj, args or {}, ctx)
	end
end

local function jsBuildStdlib(ctx, baseUrl)
	local global = {}
	local env = jsNewEnv(nil)
	env.__vars = global
	env.__defined = {}

	local function def(name, val)
		global[name] = val
		env.__defined[name] = true
	end

	def("undefined", JS_UNDEF)
	def("NaN", 0/0)
	def("Infinity", math.huge)
	def("parseInt", jsNative(function(_, args)
		return tonumber(tostring(args[1] or ""):match("^%-?%d+")) or 0/0
	end))
	def("parseFloat", jsNative(function(_, args)
		return tonumber(tostring(args[1] or "")) or 0/0
	end))
	def("isNaN", jsNative(function(_, args)
		local n = jsToNumber(args[1])
		return n ~= n
	end))
	def("String", jsNative(function(_, args) return jsToString(args[1]) end))
	def("Number", jsNative(function(_, args) return jsToNumber(args[1]) end))
	def("Boolean", jsNative(function(_, args) return jsTruthy(args[1]) end))
	def("Array", jsNative(function(_, args)
		local a = {}
		for i, v in ipairs(args) do a[i] = v end
		a.length = #a
		return a
	end))
	def("Object", jsNative(function() return {} end))

	local Math = {
		floor = jsNative(function(_, a) return math.floor(jsToNumber(a[1])) end),
		ceil = jsNative(function(_, a) return math.ceil(jsToNumber(a[1])) end),
		round = jsNative(function(_, a) return math.floor(jsToNumber(a[1])+0.5) end),
		abs = jsNative(function(_, a) return math.abs(jsToNumber(a[1])) end),
		min = jsNative(function(_, a)
			local m = math.huge
			for _, v in ipairs(a) do m = math.min(m, jsToNumber(v)) end
			return m
		end),
		max = jsNative(function(_, a)
			local m = -math.huge
			for _, v in ipairs(a) do m = math.max(m, jsToNumber(v)) end
			return m
		end),
		sqrt = jsNative(function(_, a) return math.sqrt(jsToNumber(a[1])) end),
		pow = jsNative(function(_, a) return jsToNumber(a[1]) ^ jsToNumber(a[2]) end),
		random = jsNative(function() return math.random() end),
		PI = math.pi,
	}
	def("Math", Math)

	def("JSON", {
		parse = jsNative(function(_, a)
			local ok, v = pcall(function() return HttpService:JSONDecode(tostring(a[1] or "")) end)
			if ok then return v end
			error("JSON.parse error", 0)
		end),
		stringify = jsNative(function(_, a)
			local ok, v = pcall(function() return HttpService:JSONEncode(a[1]) end)
			return ok and v or "null"
		end),
	})

	def("console", {
		log = jsNative(function(_, a, c)
			local parts = {}
			for _, v in ipairs(a) do parts[#parts+1] = jsToString(v) end
			local line = table.concat(parts, " ")
			c.logs = c.logs or {}
			c.logs[#c.logs+1] = line
			return JS_UNDEF
		end),
		warn = jsNative(function(_, a, c)
			return global.console.log(nil, a, c)
		end),
		error = jsNative(function(_, a, c)
			return global.console.log(nil, a, c)
		end),
	})

	-- location
	local location = {}
	location.href = baseUrl or ""
	location.pathname = (baseUrl or ""):match("https?://[^/]+(/[^?]*)") or "/"
	location.search = (baseUrl or ""):match("(%?.*)$") or ""
	location.hash = ""
	location.assign = jsNative(function(_, a, c)
		local u = tostring(a[1] or "")
		if u ~= "" then c.redirect = resolve(baseUrl, u) or u end
		return JS_UNDEF
	end)
	location.replace = location.assign
	def("location", location)

	-- document + body virtual DOM
	local bodyEl = {__dom=true, tag="body", props={innerHTML=""}, children={}, id=""}
	local elementsById = {}
	local document = {__dom=true, tag="document", props={}, children={bodyEl}}
	document.body = bodyEl
	document.title = ""
	document.documentElement = document

	document.write = jsNative(function(_, a, c)
		local s = ""
		for _, v in ipairs(a) do s = s .. jsToString(v) end
		c.write = (c.write or "") .. s
		bodyEl.props.innerHTML = (bodyEl.props.innerHTML or "") .. s
		return JS_UNDEF
	end)
	document.writeln = jsNative(function(_, a, c)
		a = a or {}
		a[#a+1] = "\n"
		return document.write(nil, a, c)
	end)
	document.getElementById = jsNative(function(_, a)
		local id = tostring(a[1] or "")
		return elementsById[id] or JS_UNDEF
	end)
	document.createElement = jsNative(function(_, a)
		local tag = tostring(a[1] or "div"):lower()
		return {__dom=true, tag=tag, props={}, children={}}
	end)
	document.querySelector = jsNative(function(_, a)
		local sel = tostring(a[1] or "")
		local id = sel:match("^#([%w%-%_]+)$")
		if id then return elementsById[id] or JS_UNDEF end
		return JS_UNDEF
	end)
	document.querySelectorAll = jsNative(function() return {length=0} end)
	document.getElementsByTagName = jsNative(function() return {length=0} end)

	-- Element methods as props on prototype-like shared table
	local function bindEl(el)
		el.setAttribute = jsNative(function(this, a, c)
			jsSetProp(this, tostring(a[1] or ""), a[2], c)
			if tostring(a[1] or "") == "id" then elementsById[tostring(a[2])] = this end
			return JS_UNDEF
		end)
		el.getAttribute = jsNative(function(this, a)
			return jsGetProp(this, tostring(a[1] or ""))
		end)
		el.appendChild = jsNative(function(this, a)
			local ch = a[1]
			if type(ch) == "table" then
				this.children = this.children or {}
				this.children[#this.children+1] = ch
			end
			return ch
		end)
		el.removeChild = jsNative(function(this, a)
			return a[1]
		end)
		return el
	end
	bindEl(bodyEl)

	-- Proxy property access for innerHTML on any element via jsGetProp/jsSetProp already

	def("document", document)

	local window = global
	def("window", window)
	def("self", window)
	def("top", window)
	def("parent", window)
	def("globalThis", window)
	ctx.globalThis = window
	window.location = location
	window.document = document
	window.console = global.console
	window.innerWidth = 800
	window.innerHeight = 600
	window.navigator = {userAgent = DESK or "ClaudeBrowser"}
	window.encodeURIComponent = jsNative(function(_, a) return urlencode(tostring(a[1] or "")) end)
	window.decodeURIComponent = jsNative(function(_, a) return urldecode(tostring(a[1] or "")) end)
	window.setTimeout = jsNative(function(_, a, c)
		-- no async scheduling across page loads; run immediately if delay 0
		local fn, ms = a[1], jsToNumber(a[2] or 0)
		if ms <= 0 and type(fn) == "table" and fn.__fn then
			local child = jsNewEnv(fn.env)
			pcall(function() jsExec(fn.body, child, c) end)
		end
		return 0
	end)
	window.setInterval = window.setTimeout
	window.clearTimeout = jsNative(function() return JS_UNDEF end)
	window.clearInterval = window.clearTimeout
	window.alert = jsNative(function(_, a, c)
		c.logs = c.logs or {}
		c.logs[#c.logs+1] = "[alert] "..jsToString(a[1])
		return JS_UNDEF
	end)

	-- String methods via metatable-ish: we handle a few in getProp for strings? skip - use wrappers when needed

	ctx.document = document
	ctx.location = location
	ctx.elementsById = elementsById
	ctx.baseUrl = baseUrl
	return env, global
end

local function jsRun(code, baseUrl, opts)
	opts = opts or {}
	if type(code) ~= "string" or code == "" then
		return {ok=true, write="", redirect=nil, logs={}}
	end
	if #code > JS_MAX_SCRIPT then code = code:sub(1, JS_MAX_SCRIPT) end
	local ctx = {ops=0, write="", redirect=nil, logs={}, this=nil, baseUrl=baseUrl}
	local env = select(1, jsBuildStdlib(ctx, baseUrl))
	ctx.this = env.__vars
	-- optional predefs
	if opts.documentTitle then
		env.__vars.document.title = opts.documentTitle
	end
	local ok, err = pcall(function()
		local tokens = jsTokenize(code)
		local ast = jsParse(tokens)
		jsExec(ast, env, ctx)
	end)
	return {
		ok = ok,
		error = ok and nil or tostring(err),
		write = ctx.write or "",
		redirect = ctx.redirect or (ctx.location and ctx.location.href ~= baseUrl and ctx.location.href) or nil,
		logs = ctx.logs or {},
		ops = ctx.ops,
	}
end

local function extractTagged(html, tag)
	local low, out, pos = html:lower(), {}, 1
	local openPat = "<" .. tag
	while true do
		local a = low:find(openPat, pos, true)
		if not a then break end
		local gt = html:find(">", a)
		if not gt then break end
		local close = low:find("</" .. tag .. ">", gt + 1, true)
		if not close then
			out[#out + 1] = {attrs = html:sub(a, gt), body = html:sub(gt + 1)}
			break
		end
		out[#out + 1] = {attrs = html:sub(a, gt), body = html:sub(gt + 1, close - 1)}
		pos = close + #tag + 3
	end
	return out
end

local function processScriptsForCompat(html, baseUrl)
	local extras = {}
	local redirectTo = nil
	local writeBuf = ""
	local logs = {}
	local scriptsRun = 0

	-- meta refresh
	local metaRefresh = html:match("[Mm][Ee][Tt][Aa][^>]+[Cc][Oo][Nn][Tt][Ee][Nn][Tt]%s*=%s*[\"']%s*%d+%s*;%s*[Uu][Rr][Ll]%s*=%s*([^\"']+)[\"']")
	if not metaRefresh then
		metaRefresh = html:match("[Mm][Ee][Tt][Aa][^>]+[Cc][Oo][Nn][Tt][Ee][Nn][Tt]%s*=%s*[\"']%s*%d+%s*;%s*[Uu][Rr][Ll]%s*=%s*([^\"'%s>]+)")
	end
	if metaRefresh then
		redirectTo = resolve(baseUrl, metaRefresh:match("^%s*(.-)%s*$"))
	end

	local noscriptHtml = {}
	for _, ns in ipairs(extractTagged(html, "noscript")) do
		if ns.body and ns.body:find("%S") then
			noscriptHtml[#noscriptHtml + 1] = ns.body
		end
	end

	local title = html:match("<[tT][iI][tT][lL][eE][^>]*>(.-)</[tT][iI][tT][lL][eE]>") or ""

	for _, sc in ipairs(extractTagged(html, "script")) do
		local attrs = sc.attrs or ""
		local body = sc.body or ""
		local typ = (attrs:match("[Tt][Yy][Pp][Ee]%s*=%s*[\"']([^\"']+)[\"']") or ""):lower()
		if typ:find("ld%+json") or typ:find("application/json") then
			extras[#extras + 1] = {kind = "json", text = body}
		elseif not attrs:find("[Ss][Rr][Cc]%s*=") and body:find("%S") then
			-- SPA payloads without full exec
			for _, name in ipairs({"__NEXT_DATA__", "__NUXT__", "__INITIAL_STATE__", "__PRELOADED_STATE__", "__APP_DATA__", "__DATA__"}) do
				local json = body:match(name .. "%s*=%s*(%b{})") or body:match(name .. "%s*=%s*(%b[])")
				if json and #json > 20 and #json < 200000 then
					extras[#extras + 1] = {kind = "spa", name = name, text = json}
				end
			end
			-- Ejecutar con el motor JS
			if scriptsRun < JS_MAX_SCRIPTS and #body < JS_MAX_SCRIPT then
				scriptsRun += 1
				local result = jsRun(body, baseUrl, {documentTitle = title})
				if result.write and result.write ~= "" then
					writeBuf = writeBuf .. result.write
				end
				if result.redirect and not redirectTo then
					redirectTo = result.redirect
				end
				if result.logs then
					for _, L in ipairs(result.logs) do logs[#logs+1] = L end
				end
			end
		end
	end

	local function spaToText(json)
		local texts, seen = {}, {}
		local function add(s)
			if type(s) ~= "string" then return end
			s = s:gsub("%s+", " "):match("^%s*(.-)%s*$") or s
			if #s < 12 or #s > 500 then return end
			if s:find("^https?://") or s:find("^/") then return end
			if seen[s] then return end
			seen[s] = true
			texts[#texts + 1] = s
		end
		for _, v in json:gmatch("[\"'](title|text|content|description|name|body|headline|summary|label|message|caption)[\"']%s*:%s*[\"'](.-)[\"']") do
			add((v:gsub("\\n", " "):gsub("\\u(%x%x%x%x)", function(h)
				local n = tonumber(h, 16)
				if n and n >= 32 and n < 127 then return string.char(n) end
				return ""
			end)))
		end
		for s in json:gmatch("[\"']([^\"']+)[\"']") do
			if #s >= 40 and #s <= 400 and not s:find("[{}<>]") and not s:find("^https?://") and s:find("%s") then
				add(s)
			end
		end
		return texts
	end

	local spaTexts = {}
	for _, e in ipairs(extras) do
		if e.kind == "spa" or e.kind == "json" then
			for _, t in ipairs(spaToText(e.text)) do spaTexts[#spaTexts+1] = t end
		end
	end

	return {
		redirect = redirectTo,
		noscript = noscriptHtml,
		extras = extras,
		spaTexts = spaTexts,
		write = writeBuf,
		logs = logs,
		scriptsRun = scriptsRun,
	}
end

local function applyJsCompat(html, baseUrl)
	html = html:sub(1, 700000)
	local info = processScriptsForCompat(html, baseUrl)
	local inject = {}
	for _, ns in ipairs(info.noscript) do
		inject[#inject + 1] = ns
	end
	if info.write and info.write ~= "" then
		inject[#inject + 1] = info.write
	end
	for _, e in ipairs(info.extras) do
		if e.kind == "html" then inject[#inject + 1] = e.text end
	end
	if #info.spaTexts > 0 then
		inject[#inject + 1] = "<hr/><h2>Contenido detectado (JSON / SPA)</h2>"
		for i, t in ipairs(info.spaTexts) do
			if i > 40 then break end
			inject[#inject + 1] = "<p>" .. t .. "</p>"
		end
	end
	if #inject > 0 then
		local blob = table.concat(inject, "\n")
		if html:find("</[Bb][Oo][Dd][Yy]>") then
			html = html:gsub("</[Bb][Oo][Dd][Yy]>", blob .. "</body>", 1)
		else
			html = html .. blob
		end
	end
	return html, info
end

local function parseHTML(html, base)
	local title = html:match("<[tT][iI][tT][lL][eE][^>]*>(.-)</[tT][iI][tT][lL][eE]>")
	if title then
		title = decode(title):gsub("%s+", " "):match("^%s*(.-)%s*$")
		if title == "" then title = nil end
	end
	html = html:sub(1, 600000)
	-- Quitar DOCTYPE, comentarios, XML y directivas que no son contenido
	html = html:gsub("<!%-%-.-%-%->", "")
	html = html:gsub("<![Dd][Oo][Cc][Tt][Yy][Pp][Ee][^>]*>", "")
	html = html:gsub("<%?.-%?>", "")
	html = html:gsub("<![^>]*>", "")
	-- noscript ya se inyectó como HTML; scripts se procesaron en applyJsCompat
	for _, tg in ipairs({"head", "script", "style", "svg", "noscript", "select"}) do
		html = stripTag(html, tg)
	end
	-- <textarea> y <button> se convierten en <input> para dibujarlos como caja de texto / botón
	html = html:gsub("<[tT][eE][xX][tT][aA][rR][eE][aA]([^>]*)>(.-)</[tT][eE][xX][tT][aA][rR][eE][aA]>", function(a, c)
		local v = (c:gsub("<[^>]*>", ""):gsub('"', "&quot;"))
		return '<input type="text" data-multi="1" data-v="' .. v .. '" ' .. a .. '>'
	end)
	html = html:gsub("<[bB][uU][tT][tT][oO][nN]([^>]*)>(.-)</[bB][uU][tT][tT][oO][nN]>", function(a, c)
		local ty = (getAttr(a, "type") or "submit"):lower()
		if ty ~= "submit" then return " " end
		local label = decode((c:gsub("<[^>]*>", ""))):gsub("%s+", " "):match("^%s*(.-)%s*$") or ""
		if label == "" then label = getAttr(a, "aria-label") or getAttr(a, "title") or "Enviar" end
		label = (label:gsub('"', "&quot;"))
		return '<input type="submit" data-btn="1" data-label="' .. label .. '" ' .. a .. '>'
	end)
	for _, tg in ipairs({"iframe", "template", "canvas", "object", "audio", "video"}) do
		html = stripTag(html, tg)
	end

	local blocks, runs = {}, {}
	local st = {bold = 0, italic = 0, code = 0, pre = 0, quote = 0, h = 0, href = nil, lists = {}, lastSpace = true, form = nil}
	local wc, trunc = 0, false

	local function flush()
		if st.pre > 0 then
			local parts = {}
			for _, r in ipairs(runs) do
				if r.pre then parts[#parts + 1] = r.pre end
			end
			local text = table.concat(parts)
			if text:find("%S") then blocks[#blocks + 1] = {kind = "pre", text = (text:gsub("^\n+", ""))} end
		else
			local real = false
			for _, r in ipairs(runs) do
				if r.t and not r.prefix then real = true break end
			end
			if real then
				blocks[#blocks + 1] = {kind = "flow", runs = runs, h = st.h, indent = #st.lists, quote = st.quote > 0}
			end
		end
		runs = {}
		st.lastSpace = true
	end

	local function addText(raw)
		local t = decode(raw)
		if st.pre > 0 then
			runs[#runs + 1] = {pre = t}
			return
		end
		t = t:gsub("%s+", " ")
		if t == "" then return end
		local lead, trail = t:sub(1, 1) == " ", t:sub(-1) == " "
		local first = true
		for w in t:gmatch("%S+") do
			if wc >= MAXW then trunc = true break end
			local glue = first and (not lead) and (not st.lastSpace) and #runs > 0
			first = false
			local parts = chunkWord(w)
			for k, part in ipairs(parts) do
				runs[#runs + 1] = {
					t = part, b = st.bold > 0 or st.h > 0, i = st.italic > 0, href = st.href,
					code = st.code > 0, glue = glue or k > 1,
				}
			end
			wc += 1
		end
		if first then
			if lead or trail then st.lastSpace = true end
		else
			st.lastSpace = trail
		end
	end

	local pos, n = 1, 0
	while true do
		local a, b, closing, name, attrs = html:find("<(/?)(%a[%w%-]*)([^>]*)>", pos)
		if not a then addText(html:sub(pos)) break end
		if a > pos then addText(html:sub(pos, a - 1)) end
		pos = b + 1
		name = name:lower()
		n += 1
		if n % 300 == 0 then task.wait() end
		if trunc then break end
		if closing == "/" then
			if name == "a" then st.href = nil
			elseif name == "b" or name == "strong" then st.bold = math.max(0, st.bold - 1)
			elseif name == "i" or name == "em" or name == "cite" or name == "dfn" or name == "var" then st.italic = math.max(0, st.italic - 1)
			elseif name == "code" or name == "kbd" or name == "samp" or name == "tt" then st.code = math.max(0, st.code - 1)
			elseif name == "pre" then flush() st.pre = math.max(0, st.pre - 1)
			elseif name == "form" then flush() st.form = nil
			elseif BLOCKT[name] and st.pre == 0 then
				flush()
				if name:match("^h%d$") then st.h = 0
				elseif name == "ul" or name == "ol" then table.remove(st.lists)
				elseif name == "blockquote" then st.quote = math.max(0, st.quote - 1) end
			end
		else
			if name == "a" then st.href = resolve(base, getAttr(attrs, "href"))
			elseif name == "b" or name == "strong" then st.bold += 1
			elseif name == "i" or name == "em" or name == "cite" or name == "dfn" or name == "var" then st.italic += 1
			elseif name == "code" or name == "kbd" or name == "samp" or name == "tt" then st.code += 1
			elseif name == "br" then
				if st.pre > 0 then runs[#runs + 1] = {pre = "\n"}
				elseif #runs > 0 then runs[#runs + 1] = {br = true} st.lastSpace = true end
			elseif name == "hr" then flush() blocks[#blocks + 1] = {kind = "hr"}
			elseif name == "img" then
				flush()
				local raw = getAttr(attrs, "data-src") or getAttr(attrs, "data-lazy-src") or getAttr(attrs, "data-original")
				if not raw then
					local s = getAttr(attrs, "src")
					if s and s ~= "" and (not s:find("^data:") or s:find("^data:image/png;base64,") or s:find("^data:image/jpe?g;base64,")) then raw = s end
				end
				if not raw then
					local ss = getAttr(attrs, "srcset") or getAttr(attrs, "data-srcset")
					if ss then
						local cands, curU = {}, nil
						for tok in decode(ss):gmatch("%S+") do
							local desc = tok:match("^(%d+%.?%d*[wx]),?$")
							if desc and curU then
								cands[#cands + 1] = {curU, desc}
								curU = nil
							else
								if curU then cands[#cands + 1] = {curU, ""} end
								curU = tok:gsub(",$", "")
							end
						end
						if curU then cands[#cands + 1] = {curU, ""} end
						local best, bestScore
						for _, cd in ipairs(cands) do
							local n = tonumber(cd[2]:match("^(%d+%.?%d*)")) or 0
							if cd[2]:find("x$") then n = n * 500 end
							local score = math.abs((n > 0 and n or 800) - 800)
							if not bestScore or score < bestScore then best, bestScore = cd[1], score end
						end
						raw = best
					end
				end
				local src = (raw and raw:find("^data:image/")) and raw or resolve(base, raw)
				local alt = getAttr(attrs, "alt")
				if src then
					blocks[#blocks + 1] = {
						kind = "img", src = src, alt = alt and decode(alt) or "", href = st.href,
						w = numAttr(getAttr(attrs, "width")), h = numAttr(getAttr(attrs, "height")),
					}
				end
			elseif name == "form" then
				flush()
				local act = getAttr(attrs, "action")
				st.form = {
					action = (act and act ~= "" and resolve(base, act)) or base,
					method = (getAttr(attrs, "method") or "get"):lower(),
					hidden = {}, values = {},
				}
			elseif name == "input" then
				local ty = (getAttr(attrs, "type") or "text"):lower()
				local nm = getAttr(attrs, "name")
				local val = decode(getAttr(attrs, "data-v") or getAttr(attrs, "value") or "")
				if ty == "hidden" then
					if nm and nm ~= "" and st.form then st.form.hidden[#st.form.hidden + 1] = {decode(nm), val} end
				elseif ty == "submit" or ty == "image" then
					if st.form then
						flush()
						local label = decode(getAttr(attrs, "data-label") or (val ~= "" and val) or "Buscar")
						local last = blocks[#blocks]
						if last and last.kind == "input" and last.form == st.form and not last.submit and not last.submitOnly then
							last.submit = label
						else
							blocks[#blocks + 1] = {kind = "input", itype = "submit", form = st.form, submitOnly = true, submit = label}
						end
					end
				elseif ty == "text" or ty == "search" or ty == "email" or ty == "url" or ty == "tel" or ty == "number" or ty == "password" then
					flush()
					blocks[#blocks + 1] = {
						kind = "input", itype = ty, form = st.form, name = nm and decode(nm) or nil, value = val,
						placeholder = decode(getAttr(attrs, "placeholder") or getAttr(attrs, "aria-label") or getAttr(attrs, "title") or ""),
						multi = getAttr(attrs, "data-multi") ~= nil,
					}
				end
			elseif name == "td" or name == "th" then
				if #runs > 0 and st.pre == 0 then runs[#runs + 1] = {t = "│", dim = true} st.lastSpace = true end
			elseif name == "li" then
				flush()
				local top = st.lists[#st.lists]
				local bullet = "•"
				if top then
					top.n += 1
					if top.ordered then bullet = top.n .. "." end
				end
				runs[#runs + 1] = {t = bullet, dim = true, prefix = true}
				st.lastSpace = true
			elseif name:match("^h[1-6]$") then flush() st.h = tonumber(name:sub(2))
			elseif name == "ul" or name == "ol" then flush() table.insert(st.lists, {ordered = name == "ol", n = 0})
			elseif name == "blockquote" then flush() st.quote += 1
			elseif name == "pre" then flush() st.pre += 1
			elseif BLOCKT[name] and st.pre == 0 then flush() end
		end
	end
	flush()
	return blocks, title, trunc
end

----------------------------------------------------------------- bloques auxiliares
local function words(runs, text, props)
	for w in tostring(text):gmatch("%S+") do
		local r = {t = w}
		for k, v in pairs(props or {}) do r[k] = v end
		runs[#runs + 1] = r
	end
end
local function textBlock(text, h, props)
	local runs = {}
	words(runs, text, props)
	return {kind = "flow", runs = runs, h = h or 0, indent = 0}
end
-- Sitios cuyo buscador lo dibuja JavaScript (no aparece en el HTML): se añade uno equivalente
C.ui.SITES = {
	{"youtube%.com$", function() return "https://www.youtube.com/results" end, "search_query", "Buscar en YouTube"},
	{"wikipedia%.org$", function(h) return "https://" .. h .. "/w/index.php" end, "search", "Buscar en Wikipedia"},
	{"github%.com$", function() return "https://github.com/search" end, "q", "Buscar en GitHub"},
	{"reddit%.com$", function() return "https://www.reddit.com/search/" end, "q", "Buscar en Reddit"},
	{"stackoverflow%.com$", function() return "https://stackoverflow.com/search" end, "q", "Buscar en Stack Overflow"},
	{"twitch%.tv$", function() return "https://www.twitch.tv/search" end, "term", "Buscar en Twitch"},
	{"bing%.com$", function() return "https://www.bing.com/search" end, "q", "Buscar en Bing"},
	{"^amazon%.", function(h) return "https://www." .. h .. "/s" end, "k", "Buscar en Amazon"},
	{"^ebay%.", function(h) return "https://www." .. h .. "/sch/i.html" end, "_nkw", "Buscar en eBay"},
}
C.ui.siteSearch = function(real, query, blocks)
	local host = hostOf(real)
	for _, e in ipairs(C.ui.SITES) do
		if host:find(e[1]) then
			for _, bl in ipairs(blocks or {}) do
				if bl.kind == "input" and bl.name == e[3] then return nil end -- la web ya trae su caja
			end
			return {
				kind = "input", itype = "search", name = e[3], value = query or "", placeholder = e[4], submit = "Buscar",
				form = {action = e[2](host), method = "get", hidden = {}, values = {[e[3]] = query or ""}},
			}
		end
	end
end

-- Resultados de búsqueda de YouTube (el HTML trae los datos en ytInitialData)
C.ui.jsonStrAt = function(str, init)
	local i, n = init, #str
	while i <= n do
		local ch = str:sub(i, i)
		if ch == "\\" then
			i += 2
		elseif ch == '"' then
			local raw = str:sub(init, i - 1)
			raw = raw:gsub("\\u(%x%x%x%x)", function(h)
				local ok, c = pcall(utf8.char, tonumber(h, 16))
				return ok and c or ""
			end)
			raw = raw:gsub("\\n", " "):gsub('\\(["/\\])', "%1")
			return raw
		else
			i += 1
		end
	end
end
C.ui.ytResults = function(body, base)
	local q = (base:match("search_query=([^&#]*)") or ""):gsub("%+", " ")
	q = urldecode(q)
	local out = {}
	local sb = C.ui.siteSearch(base, q, nil)
	if sb then out[#out + 1] = sb end
	local seen, n, pos = {}, 0, 1
	while n < 15 do
		local a, b, id = body:find('"videoRenderer":%s*{%s*"videoId":%s*"([%w_%-]+)"', pos)
		if not a then break end
		pos = b + 1
		if not seen[id] then
			local seg = body:sub(b, b + 7000)
			local ts = select(2, seg:find('"title":{"runs":[{"text":"', 1, true))
			local title = ts and C.ui.jsonStrAt(seg, ts + 1)
			local os_ = select(2, seg:find('"ownerText":{"runs":[{"text":"', 1, true))
			local chan = os_ and C.ui.jsonStrAt(seg, os_ + 1)
			if title and title ~= "" then
				seen[id] = true
				n += 1
				local url = "https://www.youtube.com/watch?v=" .. id
				out[#out + 1] = {kind = "img", src = "https://i.ytimg.com/vi/" .. id .. "/mqdefault.jpg", alt = title, href = url, w = 320, h = 180}
				out[#out + 1] = textBlock(title, 4, {href = url})
				out[#out + 1] = textBlock((chan or "YouTube") .. " · youtube.com", 0, {dim = true})
			end
		end
	end
	if n == 0 then return nil end
	return out
end

local function errorBlocks(url, msg)
	return {
		textBlock(":(", 1, {dim = true, b = true}),
		textBlock("No se puede acceder a este sitio", 2, {b = true}),
		textBlock(hostOf(url) .. " no ha respondido o ha bloqueado la conexión de Roblox.", 0),
		textBlock("Detalle: " .. cut(msg, 160), 0, {dim = true}),
		textBlock("Reintentar", 0, {href = url}),
	}
end

local function cloneBlocks(blocks)
	local out = {}
	for i, b in ipairs(blocks) do
		local c = {}
		for k, v in pairs(b) do
			if k == "runs" then
				local runs = {}
				for j, r in ipairs(v) do
					local rc = {}
					for rk, rv in pairs(r) do rc[rk] = rv end
					runs[j] = rc
				end
				c.runs = runs
			else
				c[k] = v
			end
		end
		out[i] = c
	end
	return out
end

----------------------------------------------------------------- traductor (Google, por lotes)
local trCache = {}
local trGen = 0

local function shouldTranslate(s)
	if type(s) ~= "string" then return false end
	if #s < 2 then return false end
	if s:match("^https?://") then return false end
	if not s:find("%a") and not s:find("[\128-\255]") then return false end
	return true
end

local function styleKey(r)
	return (r.b and "b" or "") .. (r.i and "i" or "") .. (r.code and "c" or "") .. (r.dim and "d" or "") .. "\0" .. (r.href or "")
end

local function translateMany(texts, tl)
	local result = table.create(#texts)
	local missing = {}
	for i, t in ipairs(texts) do
		local hit = trCache[tl .. "\0" .. t]
		if hit then
			result[i] = hit
		else
			missing[#missing + 1] = i
		end
	end
	local chunks, cur, curLen = {}, {}, 0
	for _, i in ipairs(missing) do
		local encLen = #urlencode(texts[i]) + 2
		if #cur > 0 and (curLen + encLen > 5200 or #cur >= 24) then
			chunks[#chunks + 1] = cur
			cur, curLen = {}, 0
		end
		cur[#cur + 1] = i
		curLen += encLen
	end
	if #cur > 0 then chunks[#chunks + 1] = cur end

	local nextChunk = 1
	local function worker()
		while true do
			local n = nextChunk
			if n > #chunks then return end
			nextChunk += 1
			local idxs = chunks[n]
			local parts = {}
			for _, i in ipairs(idxs) do
				parts[#parts + 1] = "q=" .. urlencode(texts[i])
			end
			local url = "https://translate.googleapis.com/translate_a/t?client=gtx&sl=auto&tl=" .. tl .. "&" .. table.concat(parts, "&")
			local code, body = fetch(url, {headers = {["User-Agent"] = DESK, Accept = "application/json"}})
			local ok, j = false, nil
			if code and type(body) == "string" and body:sub(1, 1) == "[" then
				ok, j = pcall(function()
					return HttpService:JSONDecode(body)
				end)
			end
			if ok and type(j) == "table" then
				for k, i in ipairs(idxs) do
					local slot = j[k]
					local tr, src = texts[i], nil
					if type(slot) == "table" then
						if type(slot[1]) == "string" and slot[1] ~= "" then tr = slot[1] end
						src = slot[2]
					elseif type(slot) == "string" and slot ~= "" then
						tr = slot
					end
					if src == tl then tr = texts[i] end
					trCache[tl .. "\0" .. texts[i]] = tr
					result[i] = tr
				end
			else
				for _, i in ipairs(idxs) do
					result[i] = texts[i]
				end
			end
		end
	end

	if #chunks <= 1 then
		worker()
	else
		local nWorkers = math.min(3, #chunks)
		local done = 0
		for _ = 1, nWorkers do
			task.spawn(function()
				pcall(worker)
				done += 1
			end)
		end
		while done < nWorkers do task.wait() end
	end
	for i = 1, #texts do
		if result[i] == nil then result[i] = texts[i] end
	end
	return result
end

local function translateBlocks(blocks, tl)
	local jobs, texts = {}, {}
	local function add(text, apply)
		if not shouldTranslate(text) then return end
		if #text > 1800 then text = text:sub(1, 1800) end
		texts[#texts + 1] = text
		jobs[#jobs + 1] = apply
	end
	for _, b in ipairs(blocks) do
		if b.kind == "flow" and b.runs then
			local groups, curG = {}, nil
			local function flushG()
				if curG then groups[#groups + 1] = curG curG = nil end
			end
			for _, r in ipairs(b.runs) do
				if r.br then
					flushG()
					groups[#groups + 1] = {br = true}
				elseif r.prefix then
					flushG()
					groups[#groups + 1] = {prefix = r}
				else
					local key = styleKey(r)
					if curG and curG.key == key then
						curG.parts[#curG.parts + 1] = r.t
					else
						flushG()
						curG = {key = key, sample = r, parts = {r.t}}
					end
				end
			end
			flushG()
			b._groups = groups
			for _, g in ipairs(groups) do
				if g.parts then
					add(table.concat(g.parts, " "), function(tr) g.tr = tr end)
				end
			end
		elseif b.kind == "img" and type(b.alt) == "string" and b.alt ~= "" then
			add(b.alt, function(tr) b.alt = tr end)
		end
	end
	if #texts == 0 then
		for _, b in ipairs(blocks) do b._groups = nil end
		return
	end
	local out = translateMany(texts, tl)
	for i, apply in ipairs(jobs) do
		apply(out[i] or texts[i])
	end
	for _, b in ipairs(blocks) do
		if b._groups then
			local runs = {}
			for _, g in ipairs(b._groups) do
				if g.br then
					runs[#runs + 1] = {br = true}
				elseif g.prefix then
					runs[#runs + 1] = g.prefix
				else
					-- Reconstruir con espacios entre palabras (glue solo dentro de una misma palabra larga)
					local text = g.tr or table.concat(g.parts, " ")
					local s = g.sample
					local any = false
					for w in tostring(text):gmatch("%S+") do
						any = true
						local parts = chunkWord(w)
						for k, part in ipairs(parts) do
							runs[#runs + 1] = {
								t = part, b = s.b, i = s.i, href = s.href, code = s.code, dim = s.dim,
								-- k>1 = trozo de la misma palabra → pegado; si no, espacio normal
								glue = k > 1,
							}
						end
					end
					if not any then
						for pi, p in ipairs(g.parts) do
							runs[#runs + 1] = {
								t = p, b = s.b, i = s.i, href = s.href, code = s.code, dim = s.dim, glue = pi > 1,
							}
						end
					end
				end
			end
			b.runs = runs
			b._groups = nil
		end
	end
end

----------------------------------------------------------------- ventana
local cam = workspace.CurrentCamera
local VS = cam and cam.ViewportSize or Vector2.new(800, 400)
local WW, WH = math.floor(math.min(780, VS.X * 0.94)), math.floor(math.min(460, VS.Y * 0.92))

local win = new("Frame", {
	Name = "Win", Size = UDim2.fromOffset(WW, WH),
	Position = UDim2.fromOffset(math.floor((VS.X - WW) / 2), math.floor((VS.Y - WH) / 2)),
	BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = false,
}, gui)
C.ui.bigCorner(win)
new("UIStroke", {Color = Color3.fromRGB(95, 99, 104), Thickness = 1}, win)

local strip = new("Frame", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.strip, BorderSizePixel = 0}, win)
-- la barra de pestañas solo redondea arriba: un relleno recto tapa las esquinas de abajo
C.ui.bigCorner(strip)
new("Frame", {Position = UDim2.new(0, 0, 1, -12), Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = C.strip, BorderSizePixel = 0}, strip)
local toolbar = new("Frame", {Position = UDim2.new(0, 0, 0, 36), Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.bar, BorderSizePixel = 0}, win)
local bm = new("ScrollingFrame", {
	Position = UDim2.new(0, 0, 0, 76), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.bar,
	BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(),
	ScrollingDirection = Enum.ScrollingDirection.X, Visible = false,
}, win)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
	VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
}, bm)
pad(bm, 8, 0, 8, 0)

-- Barra de traducción estilo Chrome (deshacer / rehacer)
local trBar = new("Frame", {
	Position = UDim2.new(0, 0, 0, 76), Size = UDim2.new(1, 0, 0, 32),
	BackgroundColor3 = Color3.fromRGB(41, 98, 255), BorderSizePixel = 0, Visible = false, ZIndex = 8,
}, win)
local trBarLabel = new("TextLabel", {
	Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -220, 1, 0), BackgroundTransparency = 1,
	Text = "Traducido", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.Gotham, TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
}, trBar)
local btnShowOriginal = new("TextButton", {
	Position = UDim2.new(1, -200, 0.5, -11), Size = UDim2.new(0, 110, 0, 22),
	BackgroundColor3 = Color3.fromRGB(66, 133, 244), Text = "Mostrar original",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamMedium, TextSize = 11, AutoButtonColor = false, ZIndex = 9,
}, trBar)
round(btnShowOriginal, 4)
local btnRetranslate = new("TextButton", {
	Position = UDim2.new(1, -82, 0.5, -11), Size = UDim2.new(0, 70, 0, 22),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255), Text = "Rehacer",
	TextColor3 = Color3.fromRGB(41, 98, 255), Font = Enum.Font.GothamMedium, TextSize = 11, AutoButtonColor = false, ZIndex = 9,
}, trBar)
round(btnRetranslate, 4)

local page = new("ScrollingFrame", {
	Position = UDim2.new(0, 0, 0, 66), Size = UDim2.new(1, 0, 1, -66), BackgroundColor3 = P().bg, ZIndex = 0,
	BorderSizePixel = 0, ScrollBarThickness = 5, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	ScrollingDirection = Enum.ScrollingDirection.Y,
}, win)
new("UIListLayout", {HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, page)
-- la página redondea abajo; su parte de arriba queda tapada por las barras (por eso ZIndex 0 y 10 px extra)
C.ui.bigCorner(page)
local col = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, page)
new("UISizeConstraint", {MaxSize = Vector2.new(900, math.huge)}, col)
new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, col)
new("UIPadding", {PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20), PaddingTop = UDim.new(0, 26), PaddingBottom = UDim.new(0, 60)}, col)

local prog = new("Frame", {
	Position = UDim2.new(0, 0, 0, 74), Size = UDim2.new(0, 0, 0, 2), BackgroundColor3 = C.blue,
	BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5,
}, win)

-- Iconos dibujados con Frames: la fuente Gotham no tiene ✕ ⋮ ▢ ☆ ◢ ↻ y salían como □
C.ui.draw = function(parent, kind, color, sc)
	sc = sc or 1
	local holder = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = parent.ZIndex + 1}, parent)
	local parts = {}
	local function mk(w, h, x, y, rot, rad, outline, thick)
		local f = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, (x or 0) * sc, 0.5, (y or 0) * sc),
			Size = UDim2.fromOffset(w * sc, h * sc), Rotation = rot or 0, BorderSizePixel = 0, ZIndex = holder.ZIndex,
			BackgroundColor3 = color, BackgroundTransparency = outline and 1 or 0,
		}, holder)
		if rad and rad > 0 then new("UICorner", {CornerRadius = UDim.new(0, rad * sc)}, f) end
		local st
		if outline then st = new("UIStroke", {Color = color, Thickness = (thick or 1.5) * math.max(sc, 0.8)}, f) end
		parts[#parts + 1] = {f = f, st = st}
		return f
	end
	if kind == "x" then
		mk(14, 2, 0, 0, 45, 1)
		mk(14, 2, 0, 0, -45, 1)
	elseif kind == "dots" then
		mk(4, 4, 0, -7, 0, 2)
		mk(4, 4, 0, 0, 0, 2)
		mk(4, 4, 0, 7, 0, 2)
	elseif kind == "square" then
		mk(11, 11, 0, 0, 0, 2, true, 1.5)
	elseif kind == "reload" then
		mk(13, 13, 0, 0, 0, 7, true, 1.5)
		mk(5, 5, 5, -5, 45, 0)
	elseif kind == "star" then
		mk(11, 11, 0, 0, 0, 1.5, true, 1.4)
		mk(11, 11, 0, 0, 45, 1.5, true, 1.4)
	elseif kind == "grip" then
		mk(3, 3, 6, 6, 0, 1.5)
		mk(3, 3, 6, 0, 0, 1.5)
		mk(3, 3, 0, 6, 0, 1.5)
	end
	local api = {}
	api.set = function(c)
		for _, p in ipairs(parts) do
			p.f.BackgroundColor3 = c
			if p.st then p.st.Color = c end
		end
	end
	api.fill = function(on)
		for _, p in ipairs(parts) do
			if p.st then p.f.BackgroundTransparency = on and 0 or 1 end
		end
	end
	return api
end

local function winBtn(txt, x)
	return new("TextButton", {
		Position = UDim2.new(1, x, 0, 0), Size = UDim2.new(0, 36, 0, 36), BackgroundColor3 = C.hover,
		BackgroundTransparency = 1, Text = txt, TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 14,
		AutoButtonColor = false, BorderSizePixel = 0,
	}, strip)
end
local btnMin, btnMax, btnClose = winBtn("—", -108), winBtn("", -72), winBtn("", -36)
C.ui.draw(btnMax, "square", C.text)
C.ui.draw(btnClose, "x", C.text)
round(btnMin, 8)
round(btnMax, 8)
C.ui.bigCorner(btnClose)
hoverFx(btnMin, 1, 0.3)
hoverFx(btnMax, 1, 0.3)
btnClose.MouseEnter:Connect(function()
	btnClose.BackgroundColor3 = C.red
	btnClose.BackgroundTransparency = 0
end)
btnClose.MouseLeave:Connect(function()
	btnClose.BackgroundTransparency = 1
end)

local maxed = false
makeDraggable(strip, win, function()
	return not maxed
end)

local btnBack = iconBtn("‹", 30, toolbar)
btnBack.Position = UDim2.new(0, 6, 0, 5)
btnBack.TextSize = 24
local btnFwd = iconBtn("›", 30, toolbar)
btnFwd.Position = UDim2.new(0, 38, 0, 5)
btnFwd.TextSize = 24
local btnReload = iconBtn("", 30, toolbar)
C.ui.draw(btnReload, "reload", C.text)
btnReload.Position = UDim2.new(0, 70, 0, 5)

local btnTr = new("TextButton", {
	Position = UDim2.new(0, 104, 0, 5), Size = UDim2.fromOffset(30, 30),
	BackgroundColor3 = Color3.fromRGB(241, 243, 244), BackgroundTransparency = 1,
	Text = "", AutoButtonColor = false,
}, toolbar)
round(btnTr, 15)
local trStroke = new("UIStroke", {Color = C.blue, Thickness = 1.5, Transparency = 1}, btnTr)
local trIcon = new("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(18, 18),
	BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = "",
}, btnTr)
local trFallback = new("TextLabel", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "Tr",
	TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14,
}, btnTr)

local omni = new("Frame", {
	Position = UDim2.new(0, 140, 0, 5), Size = UDim2.new(1, -182, 0, 30),
	BackgroundColor3 = C.omni, BorderSizePixel = 0,
}, toolbar)
round(omni, 15)
local lock = new("TextLabel", {
	Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0, 20, 1, 0), BackgroundTransparency = 1,
	Text = "🔍", TextSize = 12, Font = Enum.Font.Gotham, TextColor3 = C.dim,
}, omni)
local omniBox = new("TextBox", {
	Position = UDim2.new(0, 32, 0, 0), Size = UDim2.new(1, -66, 1, 0), BackgroundTransparency = 1,
	Text = "", PlaceholderText = "Busca en la web o escribe una URL", PlaceholderColor3 = C.dim, TextColor3 = C.text,
	Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true,
}, omni)
local btnStar = new("TextButton", {
	Position = UDim2.new(1, -30, 0, 0), Size = UDim2.new(0, 28, 1, 0), BackgroundTransparency = 1,
	Text = "", TextSize = 16, Font = Enum.Font.GothamMedium, TextColor3 = C.dim, AutoButtonColor = false,
}, omni)
C.ui.star = C.ui.draw(btnStar, "star", C.dim)
local btnMenu = iconBtn("", 30, toolbar)
C.ui.draw(btnMenu, "dots", C.text)
btnMenu.Position = UDim2.new(1, -36, 0, 5)
btnMenu.TextSize = 20

local grip = new("TextButton", {
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -8), Size = UDim2.new(0, 22, 0, 22),
	BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(150, 150, 150), TextSize = 14,
	Font = Enum.Font.Gotham, ZIndex = 12,
}, win)
C.ui.draw(grip, "grip", Color3.fromRGB(150, 150, 150))
do
	local rs, sIn, sSize = false, nil, nil
	grip.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			rs, sIn, sSize = true, i.Position, win.AbsoluteSize
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then rs = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if rs and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - sIn
			win.Size = UDim2.fromOffset(math.max(380, sSize.X + d.X), math.max(260, sSize.Y + d.Y))
		end
	end)
end

----------------------------------------------------------------- estado
local tabs, cur = {}, nil
local renderId = 0
local navigate, showTab, renderTabs, updateChrome, newTab, closeTab, switchTab, rebuildBookmarks
local refreshTrBtn, applyTranslation, updateTrBar, showOriginal, redoTranslate

local function relayout()
	local hasBm = #data.bookmarks > 0
	bm.Visible = hasBm
	local showTr = trBar.Visible
	local top = 76 + (hasBm and 28 or 0) + (showTr and 32 or 0)
	if hasBm then
		bm.Position = UDim2.new(0, 0, 0, 76)
	end
	if showTr then
		trBar.Position = UDim2.new(0, 0, 0, 76 + (hasBm and 28 or 0))
	end
	local pt = top - C.ui.rad
	page.Position = UDim2.new(0, 0, 0, pt)
	page.Size = UDim2.new(1, 0, 1, -pt)
end

local progTween
local function setProgress(state)
	if progTween then progTween:Cancel() end
	if state == "start" then
		prog.BackgroundTransparency = 0
		prog.Size = UDim2.new(0, 0, 0, 2)
		progTween = TS:Create(prog, TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0.85, 0, 0, 2)})
	else
		progTween = TS:Create(prog, TweenInfo.new(0.4), {Size = UDim2.new(1, 0, 0, 2), BackgroundTransparency = 1})
	end
	progTween:Play()
end

local renderTabsPending = false
local function renderTabsSoon()
	if renderTabsPending then return end
	renderTabsPending = true
	task.delay(0.15, function()
		renderTabsPending = false
		if renderTabs then renderTabs() end
	end)
end

----------------------------------------------------------------- render de bloques
local function clearPage()
	if C.ui.sel then C.ui.sel.reset() end
	for _, c in ipairs(col:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
end
local function sizeFor(h)
	return ({[1] = 28, [2] = 23, [3] = 19, [4] = 17, [5] = 15, [6] = 14})[h] or 15
end

local function makeFlow(b, order)
	local pg = P()
	local flow = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order,
	}, col)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Wraps = true, SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, flow)
	local topPad = (b.h and b.h > 0 and b.h <= 3) and 8 or 0
	new("UIPadding", {PaddingLeft = UDim.new(0, (b.indent or 0) * 20 + (b.quote and 12 or 0)), PaddingTop = UDim.new(0, topPad)}, flow)
	if b.quote then
		local barQ = new("Frame", {
			Position = UDim2.new(0, (b.indent or 0) * 20, 0, 0), Size = UDim2.new(0, 3, 1, 0),
			BackgroundColor3 = pg.line, BorderSizePixel = 0,
		}, flow)
		barQ.LayoutOrder = -1
	end
	local size = sizeFor(b.h)
	local runs = b.runs
	local SEL = C.ui.sel
	if SEL then SEL.regNl(flow) end
	for k, r in ipairs(runs) do
		if r.br then
			local prev = runs[k - 1]
			local sp = new("Frame", {
				Size = UDim2.new(1, 0, 0, (prev and prev.br) and 10 or 0), BackgroundTransparency = 1, LayoutOrder = k,
			}, flow)
			if SEL then SEL.regNl(sp) end
		else
			local nxt = runs[k + 1]
			local isLink = r.href ~= nil
			local color = isLink and pg.link or ((r.dim or b.quote) and pg.dim) or pg.text
			local font = r.code and Enum.Font.Code or ((r.b or r.h) and Enum.Font.GothamBold or Enum.Font.Gotham)
			local lbl = new(isLink and "TextButton" or "TextLabel", {
				Text = isLink and ("<u>" .. esc(r.t) .. "</u>") or r.t,
				RichText = isLink, Font = font, TextSize = size, TextColor3 = color,
				BackgroundColor3 = pg.code, BackgroundTransparency = r.code and 0 or 1, AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 0, size + 6), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = k,
			}, flow)
			-- Espacio entre palabras; glue=true solo pega trozos de la misma palabra larga
			local gap = (nxt and nxt.glue) and 0 or math.max(3, math.floor(size * 0.32))
			new("UIPadding", {PaddingRight = UDim.new(0, gap)}, lbl)
			if SEL then SEL.reg(lbl, r.t, r.glue, false, r.href) end
			if isLink then
				lbl.AutoButtonColor = false
				lbl.Activated:Connect(function()
					if SEL and SEL.recent() then return end
					navigate(cur, r.href)
				end)
			end
		end
	end
end

local imagesThisPage = 0
local function makeImage(b, order)
	local pg = P()
	if (b.w and b.w <= 3) or (b.h and b.h <= 3) then return end
	local maxW, maxH = b.big and 900 or 520, b.big and 600 or 380
	-- Placeholder con tamaño del HTML si viene width/height
	local phW, phH = maxW, 110
	if b.w and b.h and b.w > 3 and b.h > 3 then
		phW = math.min(b.w, maxW)
		phH = phW * b.h / b.w
		if phH > maxH then
			phH = maxH
			phW = phH * b.w / b.h
		end
		phW, phH = math.floor(phW), math.max(24, math.floor(phH))
	end
	local box = new("TextButton", {
		Size = UDim2.fromOffset(math.floor(phW), math.floor(phH)),
		BackgroundColor3 = pg.code, Text = "", AutoButtonColor = false, LayoutOrder = order,
	}, col)
	round(box, 8)
	new("UISizeConstraint", {MaxSize = Vector2.new(maxW, maxH)}, box)
	local hint = new("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1,
		Text = "🖼  " .. ((b.alt ~= "" and cut(b.alt, 80)) or "Cargando imagen…"),
		TextColor3 = pg.dim, Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true,
	}, box)
	local img = new("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
	}, box)
	local failed, retry = false, nil
	box.Activated:Connect(function()
		if C.ui.sel and C.ui.sel.recent() then return end
		if failed and retry then
			retry()
		elseif b.href then
			navigate(cur, b.href)
		end
	end)
	if not canImg then
		hint.Text = "🖼  " .. ((b.alt ~= "" and cut(b.alt, 80)) or "Imagen") .. " (tu ejecutor no soporta imágenes)"
		return
	end
	if b.src and imagesThisPage < 80 then
		imagesThisPage += 1
		local myRid = renderId
		local function load(force)
			failed = false
			box.Size = UDim2.fromOffset(math.floor(phW), math.floor(phH))
			hint.Text = "🖼  " .. ((b.alt ~= "" and cut(b.alt, 80)) or "Cargando imagen…")
			getImage(b.src, function(c)
				if not box.Parent then return end
				if not c then
					failed = true
					box.Size = UDim2.fromOffset(math.min(maxW, 300), 34)
					hint.Text = "🖼  " .. ((b.alt ~= "" and cut(b.alt, 60)) or "Imagen") .. " (toca para reintentar)"
					return
				end
				-- Preferir dimensiones reales del archivo; si faltan, usar las del HTML
				if (not c.w or not c.h) and b.w and b.h then
					c = {asset = c.asset, w = b.w, h = b.h}
				end
				img.Image = c.asset
				if hint.Parent then hint:Destroy() end
				if sizeBox(box, c, maxW, maxH) then
					if data.darkPage then
						box.BackgroundColor3 = Color3.new(1, 1, 1)
						box.BackgroundTransparency = 0
					else
						box.BackgroundTransparency = 1
					end
				end
			end, function()
				return myRid ~= renderId
			end, cur and cur.url, force)
		end
		retry = function() load(true) end
		load(false)
	else
		box.Size = UDim2.fromOffset(math.min(maxW, 280), 34)
	end
end

C.ui.submitForm = function(form, tab)
	if not form or not tab then return end
	local parts, seen = {}, {}
	for k in pairs(form.values) do seen[k] = true end
	local function add(k, v)
		parts[#parts + 1] = urlencode(k) .. "=" .. urlencode(v)
	end
	for _, hv in ipairs(form.hidden) do
		if not seen[hv[1]] then add(hv[1], hv[2]) end
	end
	for k, v in pairs(form.values) do add(k, v) end
	local q = table.concat(parts, "&")
	if form.method == "post" then
		navigate(tab, form.action, {postBody = q})
	else
		local base = (form.action:gsub("[#?].*$", ""))
		navigate(tab, base .. (q ~= "" and ("?" .. q) or ""))
	end
end

C.ui.makeInput = function(b, order)
	local pg = P()
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, b.multi and 96 or 38), BackgroundTransparency = 1, LayoutOrder = order,
	}, col)
	new("UISizeConstraint", {MaxSize = Vector2.new(580, math.huge)}, row)
	local btnW = 0
	if b.submit then
		btnW = math.clamp((utf8.len(b.submit) or 6) * 8 + 28, 64, 150)
	end
	if not b.submitOnly then
		local boxFrame = new("Frame", {
			Size = UDim2.new(1, -(btnW > 0 and (btnW + 8) or 0), 1, 0), BackgroundColor3 = pg.code, BorderSizePixel = 0,
		}, row)
		round(boxFrame, 8)
		local stroke = new("UIStroke", {Color = pg.line, Thickness = 1}, boxFrame)
		local initial = (b.form and b.name and b.form.values[b.name]) or b.value or ""
		local tb = new("TextBox", {
			Position = UDim2.new(0, 10, 0, b.multi and 6 or 0), Size = UDim2.new(1, -20, 1, b.multi and -12 or 0),
			BackgroundTransparency = 1, Text = initial,
			PlaceholderText = (b.placeholder ~= "" and b.placeholder) or "Escribe aquí…",
			PlaceholderColor3 = pg.dim, TextColor3 = pg.text, Font = Enum.Font.Gotham, TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = b.multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
			ClearTextOnFocus = false, ClipsDescendants = true, MultiLine = b.multi == true, TextWrapped = b.multi == true,
		}, boxFrame)
		if b.form and b.name then b.form.values[b.name] = initial end
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			if b.form and b.name then b.form.values[b.name] = tb.Text end
		end)
		tb.Focused:Connect(function() stroke.Color = C.blue stroke.Thickness = 2 end)
		tb.FocusLost:Connect(function(enter)
			stroke.Color = pg.line
			stroke.Thickness = 1
			if enter and not b.multi and b.form then C.ui.submitForm(b.form, cur) end
		end)
	end
	if b.submit then
		local sb = new("TextButton", {
			Position = b.submitOnly and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -btnW, 0, 0),
			Size = UDim2.new(0, btnW, 0, 38), BackgroundColor3 = C.blue, Text = b.submit,
			TextColor3 = Color3.fromRGB(32, 33, 36), Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false,
		}, row)
		round(sb, 8)
		sb.Activated:Connect(function() C.ui.submitForm(b.form, cur) end)
	end
end

local function makePre(b, order)
	local pg = P()
	local f = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = pg.code, LayoutOrder = order,
	}, col)
	round(f, 6)
	pad(f, 10, 8, 10, 8)
	new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, f)
	local text, i = b.text, 1
	while i <= #text do
		local piece = text:sub(i, i + 7999)
		i += 8000
		local pl = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Font = Enum.Font.Code,
			TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = pg.text, Text = piece, LayoutOrder = i,
		}, f)
		if C.ui.sel then
			C.ui.sel.regNl(f)
			C.ui.sel.reg(pl, piece, false, true)
		end
	end
end

----------------------------------------------------------------- IA y búsqueda de imágenes
local aiCache = {}
local QSTART = {}
for w in ("qué cómo como cuál cuales quién quien quienes quiénes cuándo cuando dónde donde cuanto cuántos cuantos cuántas cuanta por para what why how who when where which is do can debería definición definicion significado diferencia diferencias"):gmatch("%S+") do
	QSTART[w] = true
end
local function isQuestion(q)
	q = (q or ""):lower()
	if q:find("?", 1, true) or q:find("¿", 1, true) then return true end
	local first = q:match("^%s*([^%s]+)")
	local n = 0
	for _ in q:gmatch("%S+") do n += 1 end
	if first and QSTART[first] and n >= 2 then return true end
	return n >= 3
end

C.ui.geminiOnce = function(contents, sys, grounded, noThink, useQuery)
	local url = "https://generativelanguage.googleapis.com/v1beta/models/" .. GEMINI_MODEL .. ":generateContent"
	-- thinkingBudget = 0: sin "pensar" interno, responde en segundos (los modelos *-latest tardaban mucho)
	local gc = {temperature = 0.4}
	if not noThink then gc.thinkingConfig = {thinkingBudget = 0} end
	local payload = {contents = contents, generationConfig = gc}
	if sys then payload.systemInstruction = {parts = {{text = sys}}} end
	local enc = HttpService:JSONEncode(payload)
	if grounded then
		-- JSONEncode convierte {} en [] y la herramienta necesita un objeto vacío: se añade a mano
		enc = enc:sub(1, -2) .. ',"tools":[{"googleSearch":{}}]}'
	end
	local u = useQuery and (url .. "?key=" .. data.geminiKey) or url
	local code, res = fetch(u, {method = "POST", body = enc, headers = {["Content-Type"] = "application/json", ["x-goog-api-key"] = data.geminiKey}})
	if not code then return nil, tostring(res) end
	local ok, j = pcall(function()
		return HttpService:JSONDecode(res)
	end)
	if not ok or type(j) ~= "table" then return nil, "respuesta no válida (código " .. tostring(code) .. ")" end
	if j.error then return nil, tostring(j.error.message or "error de Gemini") end
	local c1 = j.candidates and j.candidates[1]
	local parts = c1 and c1.content and c1.content.parts
	local out = {}
	if type(parts) == "table" then
		for _, p in ipairs(parts) do
			if type(p.text) == "string" and p.thought ~= true then out[#out + 1] = p.text end
		end
	end
	local text = table.concat(out)
	if text == "" then return nil, "Gemini no devolvió texto" end
	-- fuentes que Google usó para responder (Grounding con la Búsqueda de Google)
	local srcs, seen = {}, {}
	local gm = c1 and c1.groundingMetadata
	if gm and type(gm.groundingChunks) == "table" then
		for _, ch in ipairs(gm.groundingChunks) do
			local w = ch.web
			if type(w) == "table" and type(w.uri) == "string" and not seen[w.uri] then
				seen[w.uri] = true
				srcs[#srcs + 1] = {u = w.uri, t = (type(w.title) == "string" and w.title ~= "") and w.title or hostOf(w.uri)}
				if #srcs >= 4 then break end
			end
		end
	end
	return text, srcs
end

-- contents = lista de turnos {role="user"|"model", parts={{text=...}}}
local function askGemini(contents, sys)
	local G = C.ui.geminiOnce
	local function attempt(grounded, useQuery)
		local t, e = G(contents, sys, grounded, false, useQuery)
		if not t and tostring(e):lower():find("thinking", 1, true) then
			t, e = G(contents, sys, grounded, true, useQuery) -- el modelo no admite desactivar el razonamiento
		end
		return t, e
	end
	local text, extra = attempt(true, false)
	if text then return text, extra end
	local low = tostring(extra or ""):lower()
	if low:find("api key", 1, true) or low:find("api_key", 1, true) or low:find("credential", 1, true) or low:find("unauthenticated", 1, true) then
		-- algunas claves antiguas solo funcionan por parámetro ?key=: se reintenta una vez así
		local t3, e3 = attempt(true, true)
		if t3 then return t3, e3 end
		return nil, tostring(extra)
	end
	-- si falló con búsqueda de Google, reintenta sin ella
	local t2, e2 = attempt(false, false)
	if t2 then return t2, {} end
	return nil, tostring(extra or e2 or "error de Gemini")
end

-- Ejecuta askGemini en otro hilo con tiempo máximo: SIEMPRE llama a cb(texto, fuentes) o cb(nil, error).
-- (Antes, si la petición se colgaba o fallaba con un error de Lua, quedaba "Pensando…" para siempre.)
C.ui.geminiAsync = function(contents, sys, cb)
	local delivered = false
	task.spawn(function()
		local ok, t, e = pcall(askGemini, contents, sys)
		if not ok then t, e = nil, tostring(t) end
		if delivered and not t then return end
		delivered = true
		cb(t, e)
	end)
	task.delay(45, function()
		if delivered then return end
		delivered = true
		cb(nil, "Gemini tardó más de 45 s en responder. Revisa tu conexión y vuelve a intentarlo.")
	end)
end

local function askWiki(q)
	local code, res = fetch("https://es.wikipedia.org/w/api.php?action=query&generator=search&gsrsearch=" .. urlencode(q) ..
		"&gsrlimit=1&prop=extracts&exintro=1&explaintext=1&exsentences=4&format=json&redirects=1")
	if not code then return nil end
	local ok, j = pcall(function()
		return HttpService:JSONDecode(res)
	end)
	if not ok or type(j) ~= "table" or not j.query or not j.query.pages then return nil end
	for _, p in pairs(j.query.pages) do
		if type(p.extract) == "string" and p.extract ~= "" then return p.extract, p.title end
	end
end

local function fmtAI(text)
	text = esc(text)
	text = text:gsub("%*%*(.-)%*%*", "<b>%1</b>")
	text = text:gsub("\n%s*%* ", "\n• "):gsub("^%s*%* ", "• ")
	text = text:gsub("\n%s*%- ", "\n• ")
	text = text:gsub("\n\n+", "\n\n")
	return text
end

local function renderAI(st)
	if not (st.label and st.label.Parent) then return end
	local text, foot, showKey, keyText = "", "", false, "Conectar Gemini"
	if st.state == "loading" then
		text = "Pensando…"
	elseif st.state == "done" then
		text = fmtAI(st.text)
		foot = st.src or ""
	else
		if st.state == "nokey" then
			text = "<b>Gemini no está conectado.</b>\nConsigue una clave gratuita de Google AI Studio (te explico paso a paso, con enlaces para copiar) y verás aquí la respuesta de IA, como en Chrome."
		else
			text = "<b>Gemini no pudo responder.</b>\n" .. esc(cut(st.err or "error desconocido", 180))
			keyText = st.badKey and "Cambiar clave" or "Revisar clave"
		end
		if st.text then
			text = text .. "\n\n<b>Mientras tanto, de Wikipedia:</b>\n" .. fmtAI(st.text)
			foot = st.src or ""
		end
		showKey = true
	end
	st.label.Text = text
	st.srcLabel.Text = foot
	if st.moreBtn then st.moreBtn.Visible = (st.state == "done") end
	if st.keyBtn then
		st.keyBtn.Visible = showKey
		st.keyBtn.Text = keyText
	end
	if st.srcBox and st.srcBox.Parent then
		for _, c in ipairs(st.srcBox:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		local list = (st.state == "done" and st.sources) or {}
		st.srcBox.Visible = #list > 0
		if #list > 0 then
			local pg = P()
			local accent = data.darkPage and Color3.fromRGB(138, 180, 248) or Color3.fromRGB(26, 115, 232)
			new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = "Fuentes", TextColor3 = pg.dim,
				Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0,
			}, st.srcBox)
			for i, s in ipairs(list) do
				local b = new("TextButton", {
					Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "» " .. cut(s.t, 48), TextColor3 = accent,
					Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false, LayoutOrder = i,
				}, st.srcBox)
				b.Activated:Connect(function()
					navigate(cur, s.u)
				end)
			end
		end
	end
end

local function startAI(tab, q)
	local hasKey = data.geminiKey ~= ""
	local key = (hasKey and "g|" or "w|") .. q
	if aiCache[key] then tab.ai = aiCache[key] return end
	local st = {state = "loading", q = q}
	tab.ai = st
	local function fail(err)
		st.state = hasKey and "error" or "nokey"
		if hasKey then
			st.err = tostring(err or "error")
			local low = st.err:lower()
			st.badKey = (low:find("api key", 1, true) or low:find("api_key", 1, true) or low:find("credential", 1, true)) and true or false
		end
		-- aviso claro con botón + resumen de Wikipedia como apoyo
		local okw, wt, wtitle = pcall(askWiki, q)
		if okw and wt then
			st.text = wt
			st.src = "Wikipedia: " .. tostring(wtitle)
		end
		pcall(renderAI, st)
	end
	if not hasKey then
		task.spawn(fail)
		return
	end
	local prompt = "Responde en español como la «Visión general creada por IA» de Google: claro, directo y sin saludos. " ..
		"Máximo 120 palabras. Si es un procedimiento, da pasos numerados cortos (1. 2. 3.); si no, un párrafo breve. " ..
		"Usa **negrita** solo para lo importante. Consulta: " .. q
	C.ui.geminiAsync({{role = "user", parts = {{text = prompt}}}}, nil, function(gtext, gextra)
		if gtext then
			gextra = type(gextra) == "table" and gextra or {}
			st.state, st.text, st.sources, st.err = "done", gtext, gextra, nil
			st.src = (#gextra > 0) and "Gemini con la Búsqueda de Google · puede contener errores" or "Generado con Gemini · puede contener errores"
			aiCache[key] = st
			pcall(renderAI, st)
		else
			fail(gextra)
		end
	end)
end

local function searchImages(q)
	local list = {}
	local function parse(body)
		for m in body:gmatch('%sm="({[^"]*})"') do
			local ok, j = pcall(function()
				return HttpService:JSONDecode(decode(m))
			end)
			if ok and type(j) == "table" and j.turl then
				list[#list + 1] = {thumb = j.turl, full = j.murl, page = j.purl}
				if #list >= 40 then return end
			end
		end
	end
	local eq = urlencode(q)
	local urls = {
		"https://www.bing.com/images/async?q=" .. eq .. "&first=1&count=40&adlt=strict&mmasync=1",
		"https://www.bing.com/images/search?q=" .. eq .. "&form=HDRSC2&adlt=strict",
	}
	for _, u in ipairs(urls) do
		local code, body = fetch(u, {headers = {["User-Agent"] = DESK}})
		if code and type(body) == "string" then parse(body) end
		if #list > 0 then break end
	end
	return list
end

local function makeImageGrid(tab, rid)
	local pg = P()
	local list = tab.images
	if #list == 0 then
		if tab.query ~= "" then makeFlow(textBlock("No se encontraron imágenes.", 0, {dim = true}), 1) end
		return
	end
	local grid = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1,
	}, col)
	new("UIGridLayout", {CellSize = UDim2.fromOffset(132, 132), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder}, grid)
	for i, it in ipairs(list) do
		local cell = new("TextButton", {
			BackgroundColor3 = pg.code, Text = "", AutoButtonColor = false, LayoutOrder = i, ClipsDescendants = true,
		}, grid)
		round(cell, 8)
		local img = new("ImageLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1,
		}, cell)
		round(img, 8)
		local cap = new("TextLabel", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 5, 1, -5), Size = UDim2.new(1, -10, 0, 16),
			BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0,
			Text = cut(hostOf(it.page or ""), 22), TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.Gotham, TextSize = 10, ZIndex = 3,
		}, cell)
		round(cap, 8)
		getImage(it.thumb, function(c)
			if c and img.Parent then
				img.Image = c.asset
				img.ImageTransparency = 0
			end
		end, function()
			return rid ~= renderId
		end)
		cell.Activated:Connect(function()
			navigate(cur, "about:image?u=" .. urlencode(it.full or it.thumb) .. "&p=" .. urlencode(it.page or ""))
		end)
	end
end

local function makeSearchHeader(tab)
	local pg = P()
	local dark = data.darkPage
	local accent = dark and Color3.fromRGB(138, 180, 248) or Color3.fromRGB(26, 115, 232)
	local hdr = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 0,
	}, col)
	new("UIListLayout", {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder}, hdr)

	-- fila superior: logo + buscador (estilo Google)
	local top = new("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = 1}, hdr)
	local logoBox = new("Frame", {Size = UDim2.new(0, 86, 1, 0), BackgroundTransparency = 1}, top)
	local logoTxt = new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, RichText = true, Font = Enum.Font.GothamBold, TextSize = 20,
		TextColor3 = pg.text, Text = '<font color="rgb(217,119,87)">Claude</font>',
	}, logoBox)
	local logoImg = new("ImageLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit}, logoBox)
	getImage(LOGO_URL, function(c)
		if c and logoImg.Parent then
			logoImg.Image = c.asset
			logoTxt:Destroy()
		end
	end)

	local sb = new("Frame", {Position = UDim2.new(0, 94, 0, 0), Size = UDim2.new(1, -94, 1, 0), BackgroundColor3 = pg.code}, top)
	round(sb, 21)
	new("UIStroke", {Color = pg.line, Thickness = 1}, sb)
	new("TextLabel", {
		Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(0, 20, 1, 0), BackgroundTransparency = 1, Text = "🔍", TextSize = 13,
		TextColor3 = pg.dim, Font = Enum.Font.Gotham,
	}, sb)
	local box = new("TextBox", {
		Position = UDim2.new(0, 40, 0, 0), Size = UDim2.new(1, -52, 1, 0), BackgroundTransparency = 1, Text = tab.query or "",
		PlaceholderText = "Buscar", PlaceholderColor3 = pg.dim, TextColor3 = pg.text, Font = Enum.Font.Gotham, TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true,
	}, sb)
	box.FocusLost:Connect(function(enter)
		if not enter then return end
		local t = box.Text
		if tab.mode == "images" then
			navigate(cur, "about:images?q=" .. urlencode(t))
		else
			local u = toURL(t)
			if u then navigate(cur, u) end
		end
	end)

	-- pestañas con subrayado (Todo / Imágenes), como en Google
	local row = new("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 2}, hdr)
	new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 20), SortOrder = Enum.SortOrder.LayoutOrder}, row)
	local function gtab(text, active, order, fn)
		local b = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1, Text = text,
			TextColor3 = active and accent or pg.dim, Font = Enum.Font.GothamMedium, TextSize = 14, AutoButtonColor = false,
			LayoutOrder = order,
		}, row)
		if active then
			new("Frame", {
				AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 3),
				BackgroundColor3 = accent, BorderSizePixel = 0,
			}, b)
		end
		b.Activated:Connect(fn)
	end
	gtab("Todo", tab.mode == "web", 1, function()
		navigate(cur, "https://html.duckduckgo.com/html/?q=" .. urlencode(tab.query or ""))
	end)
	gtab("Imágenes", tab.mode == "images", 2, function()
		navigate(cur, "about:images?q=" .. urlencode(tab.query or ""))
	end)
	new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = pg.line, BorderSizePixel = 0, LayoutOrder = 3}, hdr)

	-- tarjeta "Visión general creada por IA" (Gemini)
	if tab.mode == "web" and tab.ai then
		local card = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 4,
			BackgroundColor3 = dark and Color3.fromRGB(38, 44, 58) or Color3.fromRGB(236, 242, 254),
		}, hdr)
		round(card, 18)
		local stroke = new("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1.5}, card)
		new("UIGradient", {Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 133, 244)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(155, 114, 203)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(217, 101, 112)),
		})}, stroke)
		pad(card, 16, 14, 16, 14)
		new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, card)
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, RichText = true, Font = Enum.Font.GothamBold, TextSize = 14,
			TextColor3 = pg.text, Text = '<font color="rgb(66,133,244)">•</font>  Visión general creada por IA',
			TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1,
		}, card)
		local body = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true,
			TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = pg.text,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "", LayoutOrder = 2,
		}, card)
		local keyBtn = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(26, 115, 232),
			Text = "Conectar Gemini", TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamMedium, TextSize = 13,
			AutoButtonColor = false, Visible = false, LayoutOrder = 3,
		}, card)
		round(keyBtn, 15)
		pad(keyBtn, 16, 0, 16, 0)
		keyBtn.Activated:Connect(function()
			if C.ui.openKey then C.ui.openKey() end
		end)
		local srcBox = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = 4,
		}, card)
		new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, srcBox)
		local srcl = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextWrapped = true,
			Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = pg.dim, TextXAlignment = Enum.TextXAlignment.Left, Text = "", LayoutOrder = 5,
		}, card)
		-- "Mostrar más ⌄" -> abre el chat con Gemini. El ⌄ se dibuja con dos barras para centrarlo con el texto.
		local moreBtn = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, LayoutOrder = 6,
		}, card)
		round(moreBtn, 18)
		new("UIStroke", {Color = pg.line, Thickness = 1}, moreBtn)
		local inner = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
		}, moreBtn)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}, inner)
		new("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 20), BackgroundTransparency = 1, Text = "Mostrar más",
			TextColor3 = accent, Font = Enum.Font.GothamMedium, TextSize = 14, TextYAlignment = Enum.TextYAlignment.Center, LayoutOrder = 1,
		}, inner)
		local chev = new("Frame", {Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, LayoutOrder = 2}, inner)
		for _, sgn in ipairs({1, -1}) do
			new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(8 - sgn * 3.5, 8), Size = UDim2.fromOffset(10, 2),
				Rotation = sgn * 45, BackgroundColor3 = accent, BorderSizePixel = 0,
			}, chev)
		end
		moreBtn.Activated:Connect(function()
			local st = tab.ai
			if not st or st.state ~= "done" or not st.text then return end
			tab.chat = {msgs = {
				{role = "user", text = st.q or tab.query or ""},
				{role = "model", text = st.text, sources = st.sources},
			}}
			showTab(tab)
		end)
		tab.ai.label, tab.ai.srcLabel, tab.ai.keyBtn, tab.ai.srcBox, tab.ai.moreBtn = body, srcl, keyBtn, srcBox, moreBtn
		renderAI(tab.ai)
	end
end

----------------------------------------------------------------- chat con Gemini (modo "Mostrar más")
C.ui.RAW = "https://raw.githubusercontent.com/hernapepellote2011-star/Test-navegator/main/"
C.ui.ICON = {
	copy = C.ui.RAW .. "Copy%20icon.png",
	good = C.ui.RAW .. "Good%20icon.png",
	chrome = C.ui.RAW .. "Chrome%20icon.png",
	back = C.ui.RAW .. "Back%20icon.png",
}
C.ui.CHAT_SYS = "Eres Gemini, un asistente útil dentro de un navegador. Responde en español, claro y directo. " ..
	"Usa **negrita** solo para lo importante y bloques ``` para el código."

-- botón con icono (con texto de respaldo si el ejecutor no permite imágenes)
C.ui.imgBtn = function(parent, name, size, fallback, order)
	local b = new("TextButton", {
		Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Text = fallback, TextColor3 = P().text,
		Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = false, LayoutOrder = order or 0,
	}, parent)
	local img = new("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ImageTransparency = 1}, b)
	getImage(C.ui.ICON[name], function(c)
		if c and img.Parent then
			img.Image = c.asset
			img.ImageTransparency = 0
			b.Text = ""
		end
	end)
	return b
end

-- botón de copiar: icono Copy -> al copiar muestra Good unos segundos -> vuelve a Copy
C.ui.copyBtn = function(parent, getText, size, order)
	local XA, NA = Enum.AutomaticSize.X, Enum.AutomaticSize.None
	local btn = new("TextButton", {
		Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = order or 0,
	}, parent)
	local img = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size - 4, size - 4),
		BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Visible = false,
	}, btn)
	local lbl = new("TextLabel", {
		Size = UDim2.new(0, 0, 1, 0), AutomaticSize = XA, BackgroundTransparency = 1, Text = "Copiar", TextColor3 = P().dim,
		Font = Enum.Font.Gotham, TextSize = 11,
	}, btn)
	local assets, mode = {}, "copy"
	local function apply()
		local a = (mode == "good" and assets.good) or (mode == "copy" and assets.copy) or nil
		if a then
			img.Image = a
			img.Visible, lbl.Visible = true, false
			btn.AutomaticSize = NA
			btn.Size = UDim2.fromOffset(size, size)
		else
			img.Visible, lbl.Visible = false, true
			lbl.Text = (mode == "good" and "Copiado") or (mode == "fail" and "Sin portapapeles") or "Copiar"
			btn.AutomaticSize = XA
			btn.Size = UDim2.new(0, 0, 0, size)
		end
	end
	apply()
	for _, nm in ipairs({"copy", "good"}) do
		getImage(C.ui.ICON[nm], function(c)
			if c then
				assets[nm] = c.asset
				if btn.Parent then apply() end
			end
		end)
	end
	btn.Activated:Connect(function()
		if mode ~= "copy" then return end
		local ok = C.ui.copyText and C.ui.copyText(getText()) or false
		mode = ok and "good" or "fail"
		apply()
		task.delay(2.5, function()
			mode = "copy"
			if btn.Parent then apply() end
		end)
	end)
	return btn
end

-- separa el texto en trozos de texto normal y bloques ```código```
C.ui.splitCode = function(text)
	local out, pos = {}, 1
	while true do
		local s, e, lang, body = text:find("```([%w_%+%-#]*)[ \t]*\n?(.-)```", pos)
		if not s then break end
		if s > pos then out[#out + 1] = {kind = "text", s = text:sub(pos, s - 1)} end
		local code = body:gsub("\n+$", "")
		out[#out + 1] = {kind = "code", s = code, lang = lang}
		pos = e + 1
	end
	if pos <= #text then out[#out + 1] = {kind = "text", s = text:sub(pos)} end
	return out
end

C.ui.chatContents = function(msgs)
	local out = {}
	for _, m in ipairs(msgs) do
		if not m.err then
			local role = (m.role == "user") and "user" or "model"
			local last = out[#out]
			if last and last.role == role then
				last.parts[1].text = last.parts[1].text .. "\n\n" .. m.text
			else
				out[#out + 1] = {role = role, parts = {{text = m.text}}}
			end
		end
	end
	return out
end

C.ui.makeChat = function(tab, rid)
	local chat = tab.chat
	local pg = P()
	local dark = data.darkPage
	local accent = dark and Color3.fromRGB(138, 180, 248) or Color3.fromRGB(26, 115, 232)

	-- cabecera: volver a los resultados
	local top = new("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 1}, col)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, top)
	local back = C.ui.imgBtn(top, "back", 32, "<", 1)
	back.Activated:Connect(function()
		tab.chat = nil
		showTab(tab)
	end)
	new("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 24), BackgroundTransparency = 1, RichText = true,
		Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = pg.text, TextXAlignment = Enum.TextXAlignment.Left,
		Text = '<font color="rgb(66,133,244)">•</font>  Chat con Gemini', LayoutOrder = 2,
	}, top)

	local msgBox = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2}, col)
	new("UIListLayout", {Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder}, msgBox)

	local function rich(s)
		s = s:gsub("\n#+%s+", "\n"):gsub("^#+%s+", "")
		s = fmtAI(s)
		s = s:gsub("`([^`\n]+)`", '<font color="rgb(217,119,87)">%1</font>')
		return s
	end

	local function renderMsgs()
		if not msgBox.Parent then return end
		for _, c in ipairs(msgBox:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		for i, m in ipairs(chat.msgs) do
			if m.role == "user" then
				local row = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i}, msgBox)
				new("UIListLayout", {HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder}, row)
				local bub = new("Frame", {
					Size = UDim2.new(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundColor3 = dark and Color3.fromRGB(45, 55, 78) or Color3.fromRGB(221, 233, 253),
				}, row)
				round(bub, 16)
				pad(bub, 14, 9, 14, 9)
				local lb = new("TextLabel", {
					Size = UDim2.new(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, Text = m.text,
					TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = pg.text, TextXAlignment = Enum.TextXAlignment.Left,
				}, bub)
				new("UISizeConstraint", {MaxSize = Vector2.new(480, math.huge)}, lb)
			else
				local blk = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i}, msgBox)
				new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, blk)
				local k = 0
				for _, seg in ipairs(C.ui.splitCode(m.text)) do
					if seg.kind == "text" then
						local t = seg.s:match("^%s*(.-)%s*$")
						if t ~= "" then
							k += 1
							new("TextLabel", {
								Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true,
								TextWrapped = true, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = m.err and C.red or pg.text,
								TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = rich(t), LayoutOrder = k,
							}, blk)
						end
					else
						k += 1
						local cb = new("Frame", {
							Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = k,
							BackgroundColor3 = dark and Color3.fromRGB(26, 27, 30) or Color3.fromRGB(243, 244, 246),
						}, blk)
						round(cb, 10)
						new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, cb)
						local head = new("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 1}, cb)
						new("TextLabel", {
							Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1,
							Text = (seg.lang ~= "" and seg.lang or "código"), TextColor3 = pg.dim, Font = Enum.Font.GothamMedium,
							TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
						}, head)
						local cbtn = C.ui.copyBtn(head, function() return seg.s end, 22)
						cbtn.AnchorPoint = Vector2.new(1, 0.5)
						cbtn.Position = UDim2.new(1, -8, 0.5, 0)
						local codeLbl = new("TextLabel", {
							Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = seg.s,
							TextWrapped = true, Font = Enum.Font.Code, TextSize = 13, TextColor3 = pg.text, LayoutOrder = 2,
							TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
						}, cb)
						pad(codeLbl, 12, 2, 12, 12)
					end
				end
				-- fuentes
				if m.sources and #m.sources > 0 then
					for _, s in ipairs(m.sources) do
						k += 1
						local sb = new("TextButton", {
							Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "» " .. cut(s.t, 60), TextColor3 = accent,
							Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false, LayoutOrder = k,
						}, blk)
						sb.Activated:Connect(function() navigate(cur, s.u) end)
					end
				end
				if not m.err then
					k += 1
					local foot = new("Frame", {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = k}, blk)
					C.ui.copyBtn(foot, function() return m.text end, 22)
				end
			end
		end
		if chat.busy then
			new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "Pensando…", TextColor3 = pg.dim, Font = Enum.Font.Gotham,
				TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = #chat.msgs + 1,
			}, msgBox)
		end
		task.delay(0.05, function()
			if page.Parent and rid == renderId then page.CanvasPosition = Vector2.new(0, 1e6) end
		end)
	end
	chat.render = renderMsgs

	-- caja de texto para seguir chateando
	local inRow = new("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = pg.code, LayoutOrder = 3}, col)
	round(inRow, 23)
	new("UIStroke", {Color = pg.line, Thickness = 1}, inRow)
	local box = new("TextBox", {
		Position = UDim2.new(0, 16, 0, 0), Size = UDim2.new(1, -100, 1, 0), BackgroundTransparency = 1, Text = "",
		PlaceholderText = "Haz una pregunta de seguimiento", PlaceholderColor3 = pg.dim, TextColor3 = pg.text, Font = Enum.Font.Gotham,
		TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true,
	}, inRow)
	local sendBtn = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(70, 32), BackgroundColor3 = accent,
		Text = "Enviar", TextColor3 = dark and Color3.fromRGB(32, 33, 36) or Color3.new(1, 1, 1), Font = Enum.Font.GothamMedium,
		TextSize = 13, AutoButtonColor = false,
	}, inRow)
	round(sendBtn, 16)

	local function send()
		if chat.busy then return end
		local t = (box.Text or ""):match("^%s*(.-)%s*$")
		if t == "" then return end
		box.Text = ""
		chat.msgs[#chat.msgs + 1] = {role = "user", text = t}
		chat.busy = true
		renderMsgs()
		C.ui.geminiAsync(C.ui.chatContents(chat.msgs), C.ui.CHAT_SYS, function(txt, extra)
			chat.busy = false
			local last = chat.msgs[#chat.msgs]
			if txt and last and last.err then table.remove(chat.msgs) end -- respuesta que llegó tarde: reemplaza el aviso de error
			if txt then
				chat.msgs[#chat.msgs + 1] = {role = "model", text = txt, sources = type(extra) == "table" and extra or nil}
			else
				chat.msgs[#chat.msgs + 1] = {role = "model", text = "No pude responder: " .. tostring(extra), err = true}
			end
			if chat.render then pcall(chat.render) end
		end)
	end
	sendBtn.Activated:Connect(send)
	box.FocusLost:Connect(function(enter)
		if enter then send() end
	end)
	renderMsgs()
end

-- Lee la página de resultados de DuckDuckGo (HTML) y devuelve una lista de resultados limpios
C.ui.parseDDG = function(html)
	local out, seen = {}, {}
	local starts, pos = {}, 1
	while true do
		local s, e, attrs = html:find("<a(%s[^>]*result__a[^>]*)>", pos)
		if not s then break end
		starts[#starts + 1] = {s = s, e = e, attrs = attrs}
		pos = e + 1
	end
	for i, st in ipairs(starts) do
		local href = getAttr(st.attrs, "href")
		local cs, ce = html:find("</a>", st.e + 1, true)
		local isAd = href and (href:find("ad_provider", 1, true) or href:find("ad_domain", 1, true))
		if href and cs and not isAd then
			local nextS = starts[i + 1] and starts[i + 1].s or (#html + 1)
			local seg = html:sub(ce + 1, nextS - 1)
			local url = resolve("https://duckduckgo.com/", href)
			if url and url:match("^https?://") and not seen[url] then
				local ttl = html:sub(st.e + 1, cs - 1)
				ttl = ttl:gsub("<[^>]+>", "")
				ttl = decode(ttl)
				ttl = ttl:gsub("%s+", " ")
				ttl = ttl:match("^%s*(.-)%s*$") or ""
				if ttl ~= "" then
					seen[url] = true
					local sn = seg:match("result__snippet[^>]*>(.-)</a>") or seg:match("result__snippet[^>]*>(.-)</div>")
						or seg:match("result__snippet[^>]*>(.-)</td>") or ""
					sn = sn:gsub("<[bB]>", "\1")
					sn = sn:gsub("</[bB]>", "\2")
					sn = sn:gsub("<[sS][tT][rR][oO][nN][gG]>", "\1")
					sn = sn:gsub("</[sS][tT][rR][oO][nN][gG]>", "\2")
					sn = sn:gsub("<[^>]+>", "")
					sn = decode(sn)
					sn = sn:gsub("%s+", " ")
					sn = sn:match("^%s*(.-)%s*$") or ""
					sn = esc(sn)
					sn = sn:gsub("\1", "<b>")
					sn = sn:gsub("\2", "</b>")

					local host = hostOf(url)
					local scheme = url:match("^(https?)://") or "https"
					local path = url:match("^https?://[^/?#]+(/[^?#]*)") or ""
					local parts = {}
					for p in path:gmatch("[^/]+") do
						parts[#parts + 1] = urldecode(p)
					end
					local crumb = scheme .. "://" .. host
					if #parts > 0 then crumb = crumb .. " › " .. table.concat(parts, " › ") end

					-- nombre del sitio (es.wikipedia.org -> Wikipedia)
					local labels = {}
					for p in host:gmatch("[^%.]+") do
						labels[#labels + 1] = p
					end
					local n = #labels
					local nm = labels[n - 1] or labels[1] or host
					local SLD = {co = true, com = true, org = true, net = true, gov = true, edu = true, ac = true}
					if n >= 3 and #labels[n] == 2 and SLD[labels[n - 1]] then nm = labels[n - 2] end
					nm = nm:sub(1, 1):upper() .. nm:sub(2)

					out[#out + 1] = {url = url, title = ttl, snippet = sn, host = host, site = nm, crumb = cut(crumb, 64)}
					if #out >= 20 then break end
				end
			end
		end
	end
	return out
end

-- Dibuja la lista de resultados con el diseño de Google
C.ui.makeSerp = function(tab, rid)
	local pg = P()
	local snipCol = data.darkPage and Color3.fromRGB(189, 193, 198) or Color3.fromRGB(77, 81, 86)
	local wrap = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1,
	}, col)
	new("UIListLayout", {Padding = UDim.new(0, 20), SortOrder = Enum.SortOrder.LayoutOrder}, wrap)
	for i, r in ipairs(tab.serp) do
		local item = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i,
		}, wrap)
		new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, item)

		-- sitio: favicon redondo + nombre + ruta
		local site = new("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 1}, item)
		local fav = new("Frame", {
			Position = UDim2.new(0, 0, 0.5, -12), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = pg.code, BorderSizePixel = 0,
		}, site)
		round(fav, 12)
		local favTxt = new("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = r.host:sub(1, 1):upper(), TextColor3 = pg.dim,
			Font = Enum.Font.GothamBold, TextSize = 11,
		}, fav)
		local favImg = new("ImageLabel", {
			Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, ImageTransparency = 1,
		}, fav)
		getFavicon(r.host, function(asset)
			if favImg.Parent then
				favImg.Image = asset
				favImg.ImageTransparency = 0
				favTxt.Visible = false
			end
		end)
		new("TextLabel", {
			Position = UDim2.new(0, 34, 0, 0), Size = UDim2.new(1, -34, 0, 15), BackgroundTransparency = 1, Text = r.site,
			TextColor3 = pg.text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, site)
		new("TextLabel", {
			Position = UDim2.new(0, 34, 0, 15), Size = UDim2.new(1, -34, 0, 13), BackgroundTransparency = 1, Text = r.crumb,
			TextColor3 = pg.dim, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, site)

		-- título azul (se subraya al pasar el dedo/ratón)
		local title = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true,
			Text = esc(r.title), TextColor3 = pg.link, Font = Enum.Font.GothamMedium, TextSize = 18, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, AutoButtonColor = false,
			LayoutOrder = 2,
		}, item)
		title.MouseEnter:Connect(function()
			title.Text = "<u>" .. esc(r.title) .. "</u>"
		end)
		title.MouseLeave:Connect(function()
			title.Text = esc(r.title)
		end)
		title.Activated:Connect(function()
			navigate(cur, r.url)
		end)

		if r.snippet ~= "" then
			new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true,
				TextWrapped = true, Text = r.snippet, TextColor3 = snipCol, Font = Enum.Font.Gotham, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 3,
			}, item)
		end
	end
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = "Resultados de búsqueda de DuckDuckGo",
		TextColor3 = pg.dim, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = #tab.serp + 1,
	}, wrap)
end

----------------------------------------------------------------- pestaña nueva
local SHORTCUTS = {
	{"Wikipedia", "https://es.wikipedia.org"}, {"DuckDuckGo", "https://html.duckduckgo.com/html/"},
	{"Example", "https://example.com"}, {"Hacker News", "https://news.ycombinator.com"}, {"CNN Lite", "https://lite.cnn.com"},
}
local function buildNewTab()
	local pg = P()
	local wrap = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1,
	}, col)
	new("UIListLayout", {
		Padding = UDim.new(0, 18), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
	}, wrap)
	pad(wrap, 0, 14, 0, 0)

	local logoBox = new("Frame", {Size = UDim2.new(1, 0, 0, 70), BackgroundTransparency = 1, LayoutOrder = 1}, wrap)
	new("UISizeConstraint", {MaxSize = Vector2.new(272, 100)}, logoBox)
	local logoTxt = new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, RichText = true, Font = Enum.Font.GothamBold, TextSize = 34,
		TextColor3 = pg.text, Text = '<font color="rgb(217,119,87)">Claude</font> Navegador',
	}, logoBox)
	local logoImg = new("ImageLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit}, logoBox)
	getImage(LOGO_URL, function(c)
		if c and logoImg.Parent then
			logoImg.Image = c.asset
			logoTxt:Destroy()
			sizeBox(logoBox, c, 272, 100)
		end
	end)

	local sb = new("Frame", {Size = UDim2.new(0.92, 0, 0, 42), BackgroundColor3 = pg.code, LayoutOrder = 2}, wrap)
	round(sb, 21)
	new("UIStroke", {Color = pg.line, Thickness = 1}, sb)
	new("UISizeConstraint", {MaxSize = Vector2.new(540, 42)}, sb)
	new("TextLabel", {
		Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(0, 22, 1, 0), BackgroundTransparency = 1, Text = "🔍", TextSize = 14,
		TextColor3 = pg.dim, Font = Enum.Font.Gotham,
	}, sb)
	local box = new("TextBox", {
		Position = UDim2.new(0, 42, 0, 0), Size = UDim2.new(1, -56, 1, 0), BackgroundTransparency = 1, Text = "",
		PlaceholderText = "Busca en la web o escribe una URL", PlaceholderColor3 = pg.dim, TextColor3 = pg.text, Font = Enum.Font.Gotham,
		TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
	}, sb)
	box.FocusLost:Connect(function(enter)
		if enter then
			local u = toURL(box.Text)
			if u then navigate(cur, u) end
		end
	end)

	local btnRow = new("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 3}, wrap)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
	}, btnRow)
	local function rb(text, order, fn)
		local b = new("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 30), BackgroundColor3 = pg.code, Text = text,
			TextColor3 = pg.text, Font = Enum.Font.Gotham, TextSize = 13, AutoButtonColor = false, LayoutOrder = order,
		}, btnRow)
		round(b, 6)
		pad(b, 14, 0, 14, 0)
		hoverFx(b, 0, 0.3, pg.line)
		b.Activated:Connect(fn)
	end
	rb("Buscar en la web", 1, function()
		local u = toURL(box.Text)
		if u then navigate(cur, u) end
	end)
	rb("🖼 Buscar imágenes", 2, function()
		if box.Text:match("%S") then
			navigate(cur, "about:images?q=" .. urlencode(box.Text))
		else
			navigate(cur, "about:images?q=")
		end
	end)

	local tiles = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 4,
	}, wrap)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Wraps = true, HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,
	}, tiles)
	local list = {}
	for _, s in ipairs(SHORTCUTS) do
		list[#list + 1] = {t = s[1], u = s[2]}
	end
	for _, b in ipairs(data.bookmarks) do
		local dup = false
		for _, s in ipairs(list) do
			if s.u == b.u then dup = true end
		end
		if not dup and #list < 12 then list[#list + 1] = {t = b.t or hostOf(b.u), u = b.u} end
	end
	for i, s in ipairs(list) do
		local host = hostOf(s.u)
		local tile = new("TextButton", {
			Size = UDim2.new(0, 92, 0, 92), BackgroundColor3 = pg.code, BackgroundTransparency = 1, Text = "",
			AutoButtonColor = false, LayoutOrder = i,
		}, tiles)
		round(tile, 10)
		hoverFx(tile, 1, 0.3, pg.code)
		local circle = new("Frame", {Position = UDim2.new(0.5, -22, 0, 8), Size = UDim2.new(0, 44, 0, 44), BackgroundColor3 = hue(host)}, tile)
		round(circle, 22)
		local letter = new("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = host:sub(1, 1):upper(), TextColor3 = Color3.new(1, 1, 1),
			Font = Enum.Font.GothamBold, TextSize = 20,
		}, circle)
		getFavicon(host, function(asset)
			if asset and circle.Parent then
				circle.BackgroundColor3 = Color3.new(1, 1, 1)
				letter:Destroy()
				new("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 28, 0, 28),
					BackgroundTransparency = 1, Image = asset,
				}, circle)
			end
		end)
		new("TextLabel", {
			Position = UDim2.new(0, 4, 0, 58), Size = UDim2.new(1, -8, 0, 28), BackgroundTransparency = 1, Text = cut(s.t, 16),
			TextColor3 = pg.text, Font = Enum.Font.Gotham, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
		}, tile)
		tile.Activated:Connect(function()
			navigate(cur, s.u)
		end)
	end
end

local function renderBlocks(blocks, rid, truncated)
	local count = 0
	imagesThisPage = 0
	for i, b in ipairs(blocks) do
		if rid ~= renderId then return end
		local order = i + 1
		if b.kind == "flow" then
			makeFlow(b, order)
			count += #b.runs
		elseif b.kind == "pre" then
			makePre(b, order)
			count += 20
		elseif b.kind == "hr" then
			new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = P().line, BorderSizePixel = 0, LayoutOrder = order}, col)
		elseif b.kind == "img" then
			makeImage(b, order)
			count += 5
		elseif b.kind == "input" then
			C.ui.makeInput(b, order)
			count += 3
		end
		if count > 220 then count = 0 task.wait() end
	end
	if truncated and rid == renderId then
		makeFlow(textBlock("— Página recortada para mantener el navegador fluido —", 0, {dim = true}), #blocks + 2)
	end
end

function showTab(tab)
	renderId += 1
	local rid = renderId
	clearPage()
	page.BackgroundColor3 = P().bg
	page.CanvasPosition = Vector2.zero
	if tab.kind == "newtab" then buildNewTab() updateTrBar() return end
	if tab.chat then C.ui.makeChat(tab, rid) updateTrBar() return end
	if tab.query then makeSearchHeader(tab) end
	if tab.kind == "images" then
		if tab.images then
			makeImageGrid(tab, rid)
		else
			makeFlow(textBlock("Buscando imágenes...", 0, {dim = true}), 1)
		end
		updateTrBar()
		return
	end
	if tab.serp then
		C.ui.makeSerp(tab, rid)
		updateTrBar()
		return
	end
	if not tab.blocks then
		makeFlow(textBlock("Cargando…", 0, {dim = true}), 1)
		updateTrBar()
		return
	end
	imagesThisPage = 0
	task.spawn(renderBlocks, tab.blocks, rid, tab.truncated)
	updateTrBar()
end

----------------------------------------------------------------- pestañas y barra
function updateChrome()
	if not cur then return end
	if not omniBox:IsFocused() then
		omniBox.Text = (cur.kind == "newtab") and "" or (cur.query or cur.url or "")
	end
	if cur.query then
		lock.Text = "🔍"
	else
		lock.Text = (cur.url or ""):match("^https://") and "🔒" or (((cur.url or ""):match("^http://") and "⚠") or "🔍")
	end
	local starred = false
	for _, b in ipairs(data.bookmarks) do
		if b.u == cur.url then starred = true end
	end
	C.ui.star.set(starred and C.blue or C.dim)
	C.ui.star.fill(starred)
	btnBack.TextTransparency = (cur.hi > 1) and 0 or 0.65
	btnFwd.TextTransparency = (cur.hi < #cur.hist) and 0 or 0.65
end

function renderTabs()
	for _, c in ipairs(strip:GetChildren()) do
		if c:GetAttribute("tab") then c:Destroy() end
	end
	local avail = win.AbsoluteSize.X - 8 - 108 - 40
	local n = math.max(1, #tabs)
	local tw = math.clamp(math.floor(avail / n), 64, 200)
	local x = 8
	for _, t in ipairs(tabs) do
		local active = (t == cur)
		local b = new("TextButton", {
			Position = UDim2.new(0, x, 0, 6), Size = UDim2.new(0, tw, 0, 30),
			BackgroundColor3 = active and C.bar or C.hover,
			BackgroundTransparency = active and 0 or 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
		}, strip)
		b:SetAttribute("tab", true)
		round(b, 8)
		if active then
			new("Frame", {Position = UDim2.new(0, 0, 1, -8), Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = C.bar, BorderSizePixel = 0}, b)
		else
			b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.6 end)
			b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
		end
		local isWeb = (t.url or ""):match("^https?://") ~= nil and t.kind ~= "serp"
		local host = isWeb and hostOf(t.url) or ""
		local fav = new("Frame", {
			Position = UDim2.new(0, 9, 0.5, -8), Size = UDim2.new(0, 16, 0, 16),
			BackgroundColor3 = (t.kind == "newtab") and C.dim or ((t.kind == "serp") and Color3.fromRGB(66, 133, 244) or hue(host ~= "" and host or "x")), BorderSizePixel = 0,
		}, b)
		round(fav, 8)
		local favAsset = (isWeb and not t.loading) and favCache[host] or nil
		if favAsset then
			fav.BackgroundColor3 = Color3.new(1, 1, 1)
			new("ImageLabel", {
				Size = UDim2.new(1, -2, 1, -2), Position = UDim2.new(0, 1, 0, 1), BackgroundTransparency = 1, Image = favAsset,
			}, fav)
		else
			local letter
			if t.kind == "newtab" then letter = "+"
			elseif t.loading then letter = "…"
			elseif t.kind == "images" then letter = "🖼"
				elseif t.kind == "serp" then letter = "🔍"
			elseif isWeb then letter = host:sub(1, 1):upper()
			else letter = "•" end
			new("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10,
				TextColor3 = Color3.new(1, 1, 1), Text = letter,
			}, fav)
			if isWeb and not t.loading then getFavicon(host, function() renderTabsSoon() end) end
		end
		new("TextLabel", {
			Position = UDim2.new(0, 31, 0, 0), Size = UDim2.new(1, -57, 1, 0), BackgroundTransparency = 1,
			Text = t.loading and "Cargando…" or (t.title or "Nueva pestaña"),
			TextColor3 = active and C.text or C.dim, Font = Enum.Font.Gotham, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, b)
		local x2 = new("TextButton", {
			Position = UDim2.new(1, -24, 0.5, -9), Size = UDim2.new(0, 18, 0, 18), BackgroundColor3 = C.hover, BackgroundTransparency = 1,
			Text = "", TextColor3 = C.dim, TextSize = 11, Font = Enum.Font.GothamMedium, AutoButtonColor = false,
		}, b)
		C.ui.draw(x2, "x", C.dim, 0.7)
		round(x2, 9)
		hoverFx(x2, 1, 0.2)
		x2.Activated:Connect(function() closeTab(t) end)
		b.Activated:Connect(function() switchTab(t) end)
		x += tw + 2
	end
	local plus = iconBtn("+", 26, strip)
	plus:SetAttribute("tab", true)
	plus.Position = UDim2.new(0, x + 4, 0, 8)
	plus.TextSize = 20
	plus.Activated:Connect(function() newTab() end)
end

function switchTab(t)
	cur = t
	renderTabs()
	updateChrome()
	showTab(t)
end

function newTab(url)
	if #tabs >= 8 then return end
	local t = {title = "Nueva pestaña", url = "about:newtab", kind = "newtab", hist = {}, hi = 0, token = 0, showingOriginal = false}
	table.insert(tabs, t)
	cur = t
	renderTabs()
	navigate(t, url or "about:newtab")
end

function closeTab(t)
	local idx = table.find(tabs, t)
	if not idx then return end
	t.token += 1
	table.remove(tabs, idx)
	if #tabs == 0 then newTab() return end
	if cur == t then
		cur = tabs[math.min(idx, #tabs)]
		switchTab(cur)
	else
		renderTabs()
	end
end

----------------------------------------------------------------- navegación + traducción (deshacer / rehacer)
local function addHistory(title, url)
	if data.history[1] and data.history[1].u == url then
		data.history[1].t = title
		return
	end
	table.insert(data.history, 1, {t = title, u = url})
	while #data.history > 150 do table.remove(data.history) end
	save()
end

local function canTranslateKind(kind)
	return kind == "page" or kind == "history"
end

-- Barra estilo Chrome: visible si hay original + traducción o si se mostró original tras traducir
function updateTrBar()
	if not cur then
		trBar.Visible = false
		relayout()
		return
	end
	local hasTr = cur.trBlocks ~= nil and canTranslateKind(cur.kind)
	local showingOrig = cur.showingOriginal == true
	if hasTr then
		trBar.Visible = true
		if showingOrig then
			trBarLabel.Text = "Original · puedes rehacer la traducción"
			btnShowOriginal.Visible = false
			btnRetranslate.Visible = true
			btnRetranslate.Text = "Rehacer"
			btnRetranslate.Position = UDim2.new(1, -82, 0.5, -11)
		else
			trBarLabel.Text = "Traducido al " .. langName(cur.trLangApplied or data.trLang)
			btnShowOriginal.Visible = true
			btnRetranslate.Visible = true
			btnRetranslate.Text = "Rehacer"
			btnShowOriginal.Position = UDim2.new(1, -200, 0.5, -11)
			btnRetranslate.Position = UDim2.new(1, -82, 0.5, -11)
		end
	else
		trBar.Visible = false
	end
	relayout()
end

-- Deshacer = mostrar original (como "Show original" de Chrome)
function showOriginal()
	if not cur or not cur.rawBlocks then return end
	cur.showingOriginal = true
	cur.blocks = cur.rawBlocks
	cur.title = cur.titleRaw or cur.title
	renderTabs()
	updateChrome()
	showTab(cur)
end

-- Rehacer = volver a aplicar la traducción guardada (o traducir de nuevo)
function redoTranslate()
	if not cur then return end
	cur.showingOriginal = false
	if cur.trBlocks and cur.trLangApplied == data.trLang then
		cur.blocks = cur.trBlocks
		cur.title = cur.trTitle or cur.titleRaw or cur.title
		renderTabs()
		updateChrome()
		showTab(cur)
	else
		applyTranslation(cur, true)
	end
end

function applyTranslation(tab, force)
	if not tab or not tab.rawBlocks then return end
	trGen += 1
	local gen = trGen
	local token = tab.token
	local tl = data.trLang

	if not force and (not data.translate or not canTranslateKind(tab.kind)) then
		tab.blocks = tab.rawBlocks
		tab.title = tab.titleRaw or tab.title
		tab.showingOriginal = false
		if tab == cur then
			updateChrome()
			showTab(tab)
			renderTabs()
		end
		return
	end

	if not force and tab.trBlocks and tab.trLangApplied == tl and not tab.showingOriginal then
		tab.blocks = tab.trBlocks
		tab.title = tab.trTitle or tab.titleRaw or tab.title
		tab.showingOriginal = false
		if tab == cur then
			updateChrome()
			showTab(tab)
			renderTabs()
		end
		return
	end

	-- Si force y ya hay caché del mismo idioma, reutilizar
	if force and tab.trBlocks and tab.trLangApplied == tl then
		tab.showingOriginal = false
		tab.blocks = tab.trBlocks
		tab.title = tab.trTitle or tab.titleRaw or tab.title
		if tab == cur then
			updateChrome()
			showTab(tab)
			renderTabs()
		end
		return
	end

	if tab == cur then setProgress("start") end
	task.spawn(function()
		local copy = cloneBlocks(tab.rawBlocks)
		local title = tab.titleRaw
		pcall(function()
			translateBlocks(copy, tl)
			if shouldTranslate(title) then
				local one = translateMany({title}, tl)
				title = one[1] or title
			end
		end)
		if gen ~= trGen or tab.token ~= token then return end
		if not force and not data.translate then return end
		tab.trBlocks = copy
		tab.trLangApplied = tl
		tab.trTitle = title
		tab.blocks = copy
		tab.title = title or tab.titleRaw
		tab.showingOriginal = false
		renderTabs()
		if tab == cur then
			updateChrome()
			showTab(tab)
			setProgress("done")
		end
	end)
end

btnShowOriginal.Activated:Connect(function()
	showOriginal()
end)
btnRetranslate.Activated:Connect(function()
	redoTranslate()
end)

local function finishLoad(tab, kind, blocks, title, truncated, url)
	tab.rawBlocks = blocks
	tab.blocks = blocks
	tab.trBlocks, tab.trLangApplied, tab.trTitle = nil, nil, nil
	tab.showingOriginal = false
	tab.kind, tab.title, tab.titleRaw, tab.loading, tab.truncated = kind, title, title, false, truncated
	if kind == "page" or kind == "serp" then addHistory(title, url) end
	renderTabs()
	if tab == cur then
		updateChrome()
		showTab(tab)
		setProgress("done")
	end
	if data.translate and canTranslateKind(kind) then
		applyTranslation(tab)
	end
end

function navigate(tab, url, opts)
	if not tab then return end
	tab.token += 1
	local my = tab.token
	if not (opts and opts.noPush) then
		for i = #tab.hist, tab.hi + 1, -1 do tab.hist[i] = nil end
		table.insert(tab.hist, url)
		tab.hi = #tab.hist
	end
	tab.url = url
	tab.blocks, tab.rawBlocks, tab.query, tab.mode, tab.ai, tab.images = nil, nil, nil, nil, nil, nil
	tab.serp, tab.chat = nil, nil
	tab.trBlocks, tab.trLangApplied, tab.trTitle = nil, nil, nil
	tab.showingOriginal = false

	if url == "about:newtab" then
		tab.kind, tab.title, tab.loading = "newtab", "Nueva pestaña", false
		renderTabs()
		if tab == cur then updateChrome() showTab(tab) end
		return
	end
	if url == "about:clearhistory" then
		data.history = {}
		save()
		tab.hist[#tab.hist] = nil
		tab.hi = #tab.hist
		return navigate(tab, "about:history")
	end
	if url == "about:history" then
		local blocks = {textBlock("Historial", 1), textBlock("Borrar historial", 0, {href = "about:clearhistory"})}
		if #data.history == 0 then
			blocks[#blocks + 1] = textBlock("Todavía no has visitado ninguna página.", 0, {dim = true})
		end
		for _, h in ipairs(data.history) do
			local runs = {}
			words(runs, cut(h.t or h.u, 70), {href = h.u})
			words(runs, hostOf(h.u), {dim = true})
			blocks[#blocks + 1] = {kind = "flow", runs = runs, h = 0, indent = 0}
		end
		tab.kind, tab.title, tab.loading = "page", "Historial", false
		finishLoad(tab, "history", blocks, "Historial", false, url)
		tab.kind = "history"
		return
	end

	local iu, ip = url:match("^about:image%?u=([^&]*)&p=(.*)$")
	if iu then
		local blocks = {{kind = "img", src = urldecode(iu), alt = "Imagen", big = true}}
		local pageUrl = urldecode(ip)
		if pageUrl ~= "" then
			blocks[#blocks + 1] = textBlock("Abrir página de origen (" .. hostOf(pageUrl) .. ")", 0, {href = pageUrl})
		end
		blocks[#blocks + 1] = textBlock("Volver a los resultados", 0, {href = "about:back"})
		finishLoad(tab, "page", blocks, "Imagen", false, url)
		return
	end
	if url == "about:back" then
		tab.hist[#tab.hist] = nil
		tab.hi = #tab.hist
		if tab.hi > 1 then
			tab.hi -= 1
			return navigate(tab, tab.hist[tab.hi], {noPush = true})
		end
		return navigate(tab, "about:newtab")
	end

	local iq = url:match("^about:images%?q=(.*)$")
	if iq then
		tab.query, tab.mode = urldecode(iq), "images"
		tab.kind, tab.title = "images", (tab.query ~= "" and ("Imágenes: " .. cut(tab.query, 18)) or "Imágenes")
		if tab.query == "" then
			tab.images, tab.loading = {}, false
			renderTabs()
			if tab == cur then updateChrome() showTab(tab) end
			return
		end
		tab.loading = true
		renderTabs()
		if tab == cur then updateChrome() showTab(tab) setProgress("start") end
		task.spawn(function()
			local list = searchImages(tab.query)
			if tab.token ~= my then return end
			tab.images, tab.loading = list, false
			renderTabs()
			if tab == cur then showTab(tab) setProgress("done") end
		end)
		return
	end

	local wq = url:match("^https://html%.duckduckgo%.com/html/%?q=([^&]+)$")
	if wq then
		tab.query, tab.mode = urldecode(wq), "web"
		if isQuestion(tab.query) then startAI(tab, tab.query) end
	end

	tab.kind = "page"
	tab.loading = true
	renderTabs()
	if tab == cur then updateChrome() setProgress("start") end

	task.spawn(function()
		local viewSrc = url:match("^view%-source:(.+)$")
		local real = viewSrc or url
		local fo = {desktop = true}
		if opts and opts.postBody then
			fo.method, fo.body = "POST", opts.postBody
			fo.headers = {["Content-Type"] = "application/x-www-form-urlencoded"}
		end
		if real:find("^https?://[^/]*youtube%.com") then
			fo.headers = fo.headers or {}
			fo.headers.Cookie = "CONSENT=YES+1; SOCS=CAI"
		end
		local code, body, finalUrl = fetch(real, fo)
		if tab.token ~= my then return end
		if not code then
			return finishLoad(tab, "page", errorBlocks(real, body), "No se puede acceder", false, url)
		end
		if type(finalUrl) == "string" and finalUrl ~= "" then
			real = finalUrl
			if not viewSrc then
				tab.url = real
				if tab.hist[tab.hi] then tab.hist[tab.hi] = real end
			end
		end
		if viewSrc then
			return finishLoad(tab, "source", {
				textBlock("Código fuente de " .. cut(viewSrc, 70), 3, {b = true}),
				{kind = "pre", text = body:sub(1, 200000)},
			}, "Fuente: " .. hostOf(viewSrc), #body > 200000, url)
		end
		local head = body:sub(1, 3000):lower()
		local isHtml = head:find("<html") or head:find("<!doctype") or head:find("<body") or head:find("<div") or head:find("<p[%s>]") or head:find("<h1")
		if not isHtml then
			if body:sub(1, 4) == "\137PNG" or body:sub(1, 2) == "\255\216" then
				return finishLoad(tab, "page", {{kind = "img", src = real, alt = "Imagen", big = true}}, hostOf(real), false, url)
			end
			return finishLoad(tab, "page", {{kind = "pre", text = body:sub(1, 120000)}}, hostOf(real), #body > 120000, url)
		end

		-- YouTube: lista de vídeos con miniatura
		if real:find("^https?://[^/]*youtube%.com/results") then
			local okY, yb = pcall(C.ui.ytResults, body, real)
			if okY and yb and #yb > 0 then
				return finishLoad(tab, "page", yb, "YouTube", false, url)
			end
		end

		-- Búsqueda web: lista de resultados con el diseño de Google (si falla, se usa el render normal)
		if wq then
			local okS, list = pcall(C.ui.parseDDG, body)
			if okS and type(list) == "table" and #list > 0 then
				tab.serp = list
				return finishLoad(tab, "serp", {}, cut(tab.query or "", 22) .. " - Búsqueda", false, url)
			end
		end

		-- Capa de compatibilidad JS (noscript, redirects, document.write, JSON SPA)
		local jsInfo
		do
			local okc, html2, info = pcall(applyJsCompat, body, real)
			if okc and type(html2) == "string" then
				body = html2
				jsInfo = info
			end
		end
		if jsInfo and jsInfo.redirect and jsInfo.redirect ~= real and not (opts and opts.noRedirect) then
			-- evitar bucles simples
			tab.hist[#tab.hist] = nil
			tab.hi = #tab.hist
			return navigate(tab, jsInfo.redirect)
		end

		local ok, blocks, title, trunc = pcall(parseHTML, body, real)
		if tab.token ~= my then return end
		if not ok then
			return finishLoad(tab, "page", errorBlocks(real, blocks), "Error", false, url)
		end
		if #blocks == 0 then
			-- Página tipo SPA / login (Firebase, Google Accounts, etc.)
			local pageTitle = title
				or body:match("<[tT][iI][tT][lL][eE][^>]*>(.-)</[tT][iI][tT][lL][eE]>")
				or hostOf(real)
			if type(pageTitle) == "string" then
				pageTitle = decode(pageTitle):gsub("%s+", " "):match("^%s*(.-)%s*$") or pageTitle
			end
			local isGoogleAuth = real:find("accounts%.google%.com") or body:find("AccountsSignInUi") or body:find("Google Accounts")
			local isFirebase = real:find("firebase%.google") or real:find("console%.firebase")
			local continueUrl = body:match("[Cc]ontinue=([^&\"']+)") or body:match("continue=([^&\"']+)")
			if continueUrl then
				continueUrl = urldecode(continueUrl)
			end
			blocks = {
				textBlock(pageTitle or "Página web", 1, {b = true}),
			}
			if isGoogleAuth or isFirebase then
				blocks[#blocks + 1] = textBlock("Esta es una página de inicio de sesión o consola de Google/Firebase.", 0)
				blocks[#blocks + 1] = textBlock("Requiere JavaScript completo del navegador real (Chrome/Firefox) e inicio de sesión. No se puede usar desde este navegador in-game.", 0, {dim = true})
				if continueUrl and continueUrl:find("^https?://") then
					blocks[#blocks + 1] = textBlock("URL de destino: " .. cut(continueUrl, 80), 0, {dim = true})
				end
			else
				blocks[#blocks + 1] = textBlock("Esta página no tiene HTML visible: casi todo el contenido lo genera JavaScript (SPA).", 0)
				blocks[#blocks + 1] = textBlock("El motor JS del navegador ejecuta scripts simples, pero no frameworks como React/Angular ni apps de Google.", 0, {dim = true})
			end
			-- Enlaces útiles extraídos del HTML aunque no haya bloques de texto
			local seen = {}
			local nLinks = 0
			for href, text in body:gmatch("<[aA]%s+[^>]*[Hh][Rr][Ee][Ff]=[\"']([^\"']+)[\"'][^>]*>(.-)</[aA]>") do
				if nLinks >= 8 then break end
				local abs = resolve(real, href)
				if abs and abs:find("^https?://") and not seen[abs] and not abs:find("javascript:") then
					local label = decode((text:gsub("<[^>]+>", ""))):gsub("%s+", " "):match("^%s*(.-)%s*$") or ""
					if label == "" then label = cut(abs, 50) end
					seen[abs] = true
					nLinks += 1
					if nLinks == 1 then
						blocks[#blocks + 1] = textBlock("Enlaces detectados", 3, {b = true})
					end
					blocks[#blocks + 1] = textBlock(cut(label, 60), 0, {href = abs})
				end
			end
			blocks[#blocks + 1] = textBlock("Ver código fuente", 0, {href = "view-source:" .. real})
			title = pageTitle or title
		end
		-- Sitios con buscador hecho por JavaScript (YouTube, Wikipedia…): se añade la caja de búsqueda
		do
			local okS, sbk = pcall(C.ui.siteSearch, real, nil, blocks)
			if okS and sbk then table.insert(blocks, 1, sbk) end
		end
		finishLoad(tab, "page", blocks, title or hostOf(real), trunc, url)
	end)
end

----------------------------------------------------------------- favoritos
function rebuildBookmarks()
	for _, c in ipairs(bm:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	for i, b in ipairs(data.bookmarks) do
		local chip = new("TextButton", {
			Text = cut(b.t or b.u, 18), AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 22),
			LayoutOrder = i, BackgroundColor3 = C.hover, BackgroundTransparency = 1, TextColor3 = C.text, Font = Enum.Font.Gotham,
			TextSize = 12, AutoButtonColor = false,
		}, bm)
		round(chip, 11)
		pad(chip, 9, 0, 9, 0)
		hoverFx(chip, 1, 0.3)
		chip.Activated:Connect(function()
			navigate(cur, b.u)
		end)
	end
	relayout()
end

btnStar.Activated:Connect(function()
	if not cur or (cur.kind ~= "page" and cur.kind ~= "history" and cur.kind ~= "source") then return end
	for i, b in ipairs(data.bookmarks) do
		if b.u == cur.url then
			table.remove(data.bookmarks, i)
			save()
			rebuildBookmarks()
			updateChrome()
			return
		end
	end
	table.insert(data.bookmarks, {t = cur.titleRaw or cur.title, u = cur.url})
	save()
	rebuildBookmarks()
	updateChrome()
end)

----------------------------------------------------------------- botón traducir
local trIconUrlLoaded = nil
function refreshTrBtn()
	local dark = data.darkPage
	if not dark then
		btnTr.BackgroundColor3 = Color3.fromRGB(241, 243, 244)
		btnTr.BackgroundTransparency = 0
		trFallback.TextColor3 = Color3.fromRGB(32, 33, 36)
	else
		btnTr.BackgroundTransparency = 1
		trFallback.TextColor3 = C.text
	end
	trStroke.Transparency = data.translate and 0 or 1
	trStroke.Thickness = data.translate and 2 or 1
	local url = dark and TR_ICON_DARK or TR_ICON_LIGHT
	if trIconUrlLoaded == url and trIcon.Image ~= "" then return end
	trIconUrlLoaded = url
	getImage(url, function(c)
		if trIconUrlLoaded ~= url then return end
		if c and c ~= false then
			trIcon.Image = c.asset
			trFallback.Visible = false
		else
			trIcon.Image = ""
			trFallback.Visible = true
		end
	end)
end

local trItem, langItem
local function refreshTrMenu()
	if trItem then
		trItem.Text = data.translate and "  Traducción automática: sí" or "  Traducción automática: no"
	end
	if langItem then
		langItem.Text = "  Idioma: " .. langName(data.trLang)
	end
end

btnTr.Activated:Connect(function()
	data.translate = not data.translate
	save()
	refreshTrBtn()
	refreshTrMenu()
	if cur then
		if data.translate then
			applyTranslation(cur)
		else
			-- Al desactivar auto, no borramos la traducción de la página actual:
			-- se puede seguir usando Mostrar original / Rehacer en la barra.
			if cur.trBlocks and not cur.showingOriginal then
				-- deja la página traducida visible; solo deja de autotraducir las siguientes
			elseif cur.rawBlocks then
				cur.blocks = cur.rawBlocks
				cur.title = cur.titleRaw or cur.title
				cur.showingOriginal = false
				showTab(cur)
			end
			updateTrBar()
		end
	end
end)
refreshTrBtn()

----------------------------------------------------------------- diálogo Gemini (tutorial + clave)
do -- bloque aislado: no suma variables locales al script principal (límite de 200 de Luau)
local GuiService = game:GetService("GuiService")
local kdlg = new("Frame", {
	Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Visible = false, ZIndex = 40,
}, win)
C.ui.bigCorner(kdlg)
local kcard = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, -16, 1, -16),
	BackgroundColor3 = C.bar, ZIndex = 41,
}, kdlg)
round(kcard, 12)
new("UISizeConstraint", {MaxSize = Vector2.new(460, 620)}, kcard)
new("TextLabel", {
	Position = UDim2.new(0, 16, 0, 10), Size = UDim2.new(1, -32, 0, 24), BackgroundTransparency = 1,
	Text = "Conectar Gemini: clave de API gratis", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42,
}, kcard)

-- zona con el tutorial (se desplaza)
local ksc = new("ScrollingFrame", {
	Position = UDim2.new(0, 8, 0, 40), Size = UDim2.new(1, -16, 1, -156), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 4, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 42,
}, kcard)
new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, ksc)
pad(ksc, 8, 2, 8, 8)

local kOrder = 0
local function copyText(s)
	local fn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
	if not fn then return false end
	local ok = pcall(fn, s)
	return ok
end
C.ui.copyText = copyText
local hasClip = (setclipboard or toclipboard or (Clipboard and Clipboard.set)) ~= nil

----------------------------------------------------------------- SELECTOR DE TEXTO
-- Mantén pulsada una palabra (o clic sostenido) y arrastra. Al soltar sale la barra:
-- Seleccionar todo · Copiar · [icono] Abrir (solo si lo seleccionado es un sitio web → nueva pestaña)
do
	local GuiService = game:GetService("GuiService")
	local S = {words = {}, anchor = nil, focus = nil, mode = nil, off = Vector2.zero, lastSel = 0, has = false, url = nil}
	C.ui.sel = S
	local SEL_BG = Color3.fromRGB(100, 150, 255)
	local TXT = 13
	local TLD = {}
	for t in ("com net org io co es mx ar cl pe ve uk us de fr it br ru jp cn kr in app dev ai gg tv me info xyz online site tech edu gov ly to gl be nl se no fi pl pt ch at ie nz au ca eu cc fm gd sh cloud page wiki blog shop store live"):gmatch("%S+") do
		TLD[t] = true
	end

	local function isPtr(i)
		local t = i.UserInputType
		return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
	end
	local function rectDist(p, a, s)
		local dx = math.max(a.X - p.X, 0, p.X - (a.X + s.X))
		local dy = math.max(a.Y - p.Y, 0, p.Y - (a.Y + s.Y))
		return math.sqrt(dx * dx + dy * dy)
	end
	local function insideObj(o, pos)
		if not o or not o.Parent or not o.Visible then return false end
		local a, s = o.AbsolutePosition, o.AbsoluteSize
		for _, dy in ipairs({0, GuiService:GetGuiInset().Y}) do
			if rectDist(pos + Vector2.new(0, dy), a, s) == 0 then return true end
		end
		return false
	end

	----- interfaz: barra + asas
	local bar = new("Frame", {
		Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(41, 42, 45),
		BorderSizePixel = 0, Visible = false, ZIndex = 60,
	}, gui)
	round(bar, 8)
	new("UIStroke", {Color = Color3.fromRGB(95, 99, 104), Thickness = 1}, bar)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 2),
	}, bar)
	pad(bar, 4, 0, 4, 0)

	local function barBtn(text, order, withIcon)
		local b = new("TextButton", {
			Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(78, 80, 85),
			BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = order, ZIndex = 61,
		}, bar)
		round(b, 6)
		hoverFx(b, 1, 0.3)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5),
		}, b)
		pad(b, 8, 0, 8, 0)
		local ico
		if withIcon then
			-- icono del navegador minimizado, del mismo tamaño que la letra
			ico = new("ImageLabel", {
				Size = UDim2.fromOffset(TXT, TXT), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
				LayoutOrder = 1, ZIndex = 62, Visible = false,
			}, b)
		end
		local lb = new("TextLabel", {
			Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = text,
			TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = TXT, LayoutOrder = 2, ZIndex = 62,
		}, b)
		return b, lb, ico
	end
	local bAll = barBtn("Seleccionar todo", 1, false)
	local bCopy, bCopyLbl = barBtn("Copiar", 2, false)
	local bOpen, _, bOpenIco = barBtn("Abrir", 3, true)
	bOpen.Visible = false
	getImage(C.ui.ICON.chrome, function(c)
		if c and bOpenIco.Parent then
			bOpenIco.Image = c.asset
			bOpenIco.Visible = true
		end
	end)

	local function mkHandle()
		local h = new("Frame", {
			Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.fromRGB(66, 133, 244), BorderSizePixel = 0,
			Visible = false, ZIndex = 59, Active = true,
		}, gui)
		round(h, 8)
		return h
	end
	local h1, h2 = mkHandle(), mkHandle()

	----- registro de palabras
	function S.reg(l, t, glue, whole, href)
		local idx = #S.words + 1
		S.words[idx] = {l = l, t = t, glue = glue, whole = whole, href = href}
		l.InputBegan:Connect(function(i)
			S.press(idx, i)
		end)
	end
	function S.regNl(o)
		S.words[#S.words + 1] = {l = o, nl = true}
	end
	function S.recent()
		return S.mode ~= nil or (os.clock() - S.lastSel) < 0.45
	end
	function S.range()
		if not S.anchor or not S.focus then return nil end
		return math.min(S.anchor, S.focus), math.max(S.anchor, S.focus)
	end

	function S.text()
		local lo, hi = S.range()
		if not lo then return "" end
		local out, startOfLine = {}, true
		for k = lo, hi do
			local w = S.words[k]
			if w and w.l.Parent then
				if w.nl then
					if not startOfLine then out[#out + 1] = "\n" startOfLine = true end
				else
					if not startOfLine and not w.glue then out[#out + 1] = " " end
					out[#out + 1] = w.t
					startOfLine = false
					if w.whole then out[#out + 1] = "\n" startOfLine = true end
				end
			end
		end
		return (table.concat(out):gsub("^%s+", ""):gsub("%s+$", ""))
	end

	function S.detectUrl()
		local lo, hi = S.range()
		if not lo then return nil end
		-- 1) todo lo seleccionado es el mismo enlace
		local href, same = nil, true
		for k = lo, hi do
			local w = S.words[k]
			if w and not w.nl then
				if not w.href or (href and href ~= w.href) then same = false break end
				href = href or w.href
			end
		end
		if same and href and href:find("^https?://") then return href end
		-- 2) el texto seleccionado parece una dirección web
		local t = S.text():match("^%s*(%S+)%s*$")
		if not t then return nil end
		t = t:gsub("[%.,;:!%?%)%]\"']+$", ""):gsub("^[%(%[\"']+", "")
		if t:find("^https?://[%w%-%.]+") then return t end
		local host = t:match("^([^/%?#]+)")
		if host and host:find("^[%w%-%.]+$") and host:find("%.") then
			local tld = host:match("%.(%a+)$")
			if tld and TLD[tld:lower()] and not host:find("%.%.") then
				return "https://" .. t
			end
		end
		return nil
	end

	----- pintar selección / colocar barra y asas
	function S.paint()
		local lo, hi = S.range()
		for k, w in ipairs(S.words) do
			if not w.nl and w.l.Parent then
				local want = (lo ~= nil) and k >= lo and k <= hi
				if want ~= (w.sel or false) then
					w.sel = want
					local l = w.l
					if want then
						w.obgT, w.obgC = l.BackgroundTransparency, l.BackgroundColor3
						l.BackgroundColor3 = SEL_BG
						l.BackgroundTransparency = 0.55
					else
						l.BackgroundTransparency = w.obgT or 1
						if w.obgC then l.BackgroundColor3 = w.obgC end
					end
				end
			end
		end
		S.has = lo ~= nil
		S.place()
	end

	function S.place()
		local lo, hi = S.range()
		if not lo then
			bar.Visible, h1.Visible, h2.Visible = false, false, false
			return
		end
		local first, last
		for k = lo, hi do
			local w = S.words[k]
			if w and not w.nl and w.l.Parent then
				first = first or w
				last = w
			end
		end
		if not first then
			bar.Visible, h1.Visible, h2.Visible = false, false, false
			return
		end
		local pp, ps = page.AbsolutePosition, page.AbsoluteSize
		local function vis(w)
			local a, s = w.l.AbsolutePosition, w.l.AbsoluteSize
			return a.Y >= pp.Y - 2 and a.Y + s.Y <= pp.Y + ps.Y + 2, a, s
		end
		local okA, aA, sA = vis(first)
		local okB, aB, sB = vis(last)
		h1.Visible = okA
		if okA then h1.Position = UDim2.fromOffset(aA.X - 8, aA.Y + sA.Y - 2) end
		h2.Visible = okB
		if okB then h2.Position = UDim2.fromOffset(aB.X + sB.X - 8, aB.Y + sB.Y - 2) end
		if S.mode then
			bar.Visible = false
			return
		end
		bar.Visible = true
		local bw = math.max(bar.AbsoluteSize.X, 200)
		local wp, ws = win.AbsolutePosition, win.AbsoluteSize
		local bx = math.clamp(aA.X, wp.X + 6, math.max(wp.X + 6, wp.X + ws.X - bw - 6))
		local by = aA.Y - 42
		if not okA or by < pp.Y then
			by = (okB and (aB.Y + sB.Y + 22)) or (pp.Y + 8)
		end
		by = math.clamp(by, pp.Y + 4, math.max(pp.Y + 4, pp.Y + ps.Y - 40))
		bar.Position = UDim2.fromOffset(bx, by)
	end

	function S.finish()
		local lo = S.range()
		if not lo then return end
		S.url = S.detectUrl()
		bOpen.Visible = S.url ~= nil
		bCopyLbl.Text = "Copiar"
		S.place()
		task.delay(0.06, function()
			if S.has and not S.mode then S.place() end
		end)
	end

	function S.clear()
		S.anchor, S.focus, S.mode, S.url = nil, nil, nil, nil
		S.paint()
		page.ScrollingEnabled = true
	end

	function S.reset()
		S.words = {}
		S.anchor, S.focus, S.mode, S.url, S.has = nil, nil, nil, nil, false
		bar.Visible, h1.Visible, h2.Visible = false, false, false
		page.ScrollingEnabled = true
	end

	----- punteros
	function S.calib(pos, obj)
		local a, s = obj.AbsolutePosition, obj.AbsoluteSize
		local best, bd = Vector2.zero, math.huge
		for _, dy in ipairs({0, GuiService:GetGuiInset().Y}) do
			local off = Vector2.new(0, dy)
			local d = rectDist(pos + off, a, s)
			if d < bd then best, bd = off, d end
		end
		S.off = best
	end

	function S.hit(pos)
		local p = pos + S.off
		local pp, ps = page.AbsolutePosition, page.AbsoluteSize
		local best, bd = nil, 14
		for k, w in ipairs(S.words) do
			if not w.nl and w.l.Parent then
				local a, s = w.l.AbsolutePosition, w.l.AbsoluteSize
				if a.Y + s.Y >= pp.Y and a.Y <= pp.Y + ps.Y then
					local d = rectDist(p, a, s)
					if d < bd then
						best, bd = k, d
						if d == 0 then break end
					end
				end
			end
		end
		return best
	end

	function S.press(idx, i)
		if not isPtr(i) or S.mode then return end
		local alive, p0 = true, i.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
				alive = false
			end
		end)
		task.delay(0.42, function()
			if not alive or S.mode then return end
			if (i.Position - p0).Magnitude > 12 then return end
			local w = S.words[idx]
			if not w or not w.l.Parent then return end
			S.calib(i.Position, w.l)
			S.anchor, S.focus, S.mode = idx, idx, "drag"
			page.ScrollingEnabled = false
			S.lastSel = os.clock()
			S.paint()
		end)
	end

	for which, h in pairs({start = h1, ["end"] = h2}) do
		h.InputBegan:Connect(function(i)
			if not isPtr(i) then return end
			local lo, hi = S.range()
			if not lo then return end
			if which == "start" then S.anchor, S.focus = hi, lo else S.anchor, S.focus = lo, hi end
			S.calib(i.Position, h)
			S.mode = "handle"
			page.ScrollingEnabled = false
			S.lastSel = os.clock()
			S.place()
		end)
	end

	UIS.InputChanged:Connect(function(i)
		if not S.mode then return end
		local t = i.UserInputType
		if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
		local p = i.Position + S.off
		local pp, ps = page.AbsolutePosition, page.AbsoluteSize
		if p.Y < pp.Y + 24 then
			page.CanvasPosition = page.CanvasPosition - Vector2.new(0, 10)
		elseif p.Y > pp.Y + ps.Y - 24 then
			page.CanvasPosition = page.CanvasPosition + Vector2.new(0, 10)
		end
		local idx = S.hit(i.Position)
		if idx and idx ~= S.focus then
			S.focus = idx
			S.paint()
		end
	end)

	UIS.InputEnded:Connect(function(i)
		if not S.mode or not isPtr(i) then return end
		S.mode = nil
		page.ScrollingEnabled = true
		S.lastSel = os.clock()
		S.finish()
	end)

	UIS.InputBegan:Connect(function(i)
		if not S.has or not isPtr(i) then return end
		if insideObj(bar, i.Position) or insideObj(h1, i.Position) or insideObj(h2, i.Position) then return end
		S.clear()
	end)

	page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if S.has then S.place() end
	end)
	win:GetPropertyChangedSignal("Visible"):Connect(function()
		if not win.Visible and S.has then S.clear() end
	end)

	----- botones de la barra
	bAll.Activated:Connect(function()
		local firstK, lastK
		for k, w in ipairs(S.words) do
			if not w.nl and w.l.Parent then
				firstK = firstK or k
				lastK = k
			end
		end
		if not firstK then return end
		S.anchor, S.focus = firstK, lastK
		S.paint()
		S.finish()
	end)
	bCopy.Activated:Connect(function()
		local ok = copyText(S.text())
		bCopyLbl.Text = ok and "¡Copiado!" or "Sin portapapeles"
		task.delay(1.3, function()
			if bCopyLbl.Parent then bCopyLbl.Text = "Copiar" end
		end)
	end)
	bOpen.Activated:Connect(function()
		local u = S.url
		if not u then return end
		S.clear()
		if #tabs >= 8 then navigate(cur, u) else newTab(u) end
	end)
end

local function stepBox(title, body, titleColor)
	kOrder += 1
	local f = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.omni, LayoutOrder = kOrder, ZIndex = 42,
	}, ksc)
	round(f, 10)
	pad(f, 10, 8, 10, 10)
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, f)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = title,
		TextColor3 = titleColor or C.blue, Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 43,
	}, f)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = body, RichText = true,
		TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, ZIndex = 43,
	}, f)
	return f
end

-- fila con el enlace + botón Copiar + botón Abrir
local function linkRow(parent, url, order)
	local row = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 43}, parent)
	local box = new("TextBox", {
		Size = UDim2.new(1, -140, 1, 0), BackgroundColor3 = C.bar, Text = url, TextColor3 = C.blue, Font = Enum.Font.Gotham,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, TextEditable = not hasClip,
		ClipsDescendants = true, ZIndex = 44,
	}, row)
	round(box, 8)
	pad(box, 8, 0, 8, 0)
	local function small(txt, x, w, bg, fg)
		local b = new("TextButton", {
			Position = UDim2.new(1, x, 0, 0), Size = UDim2.new(0, w, 1, 0), BackgroundColor3 = bg, Text = txt, TextColor3 = fg,
			Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false, ZIndex = 44,
		}, row)
		round(b, 8)
		return b
	end
	local copyBtn = small("Copiar", -134, 64, C.blue, Color3.fromRGB(32, 33, 36))
	local openBtn = small("Abrir", -64, 64, C.hover, C.text)
	local function flash(btn, txt, back)
		btn.Text = txt
		task.delay(1.6, function()
			if btn.Parent then btn.Text = back end
		end)
	end
	copyBtn.Activated:Connect(function()
		if copyText(url) then
			flash(copyBtn, "¡Copiado!", "Copiar")
		else
			box.TextEditable = true
			box:CaptureFocus()
			flash(copyBtn, "Mantén", "Copiar")
		end
	end)
	openBtn.Activated:Connect(function()
		copyText(url) -- por si no se puede abrir: queda copiado para pegarlo en Chrome
		local ok = pcall(function()
			GuiService:OpenBrowserWindow(url)
		end)
		flash(openBtn, ok and "Abriendo…" or "Copiado", "Abrir")
	end)
	return row
end

-- ===== contenido del tutorial =====
stepBox("¿Para qué sirve?",
	"Con una clave <b>gratuita</b> de Google (Gemini) el navegador muestra la <b>«Visión general creada por IA»</b> al buscar, igual que Chrome. " ..
	"Tarda unos 2 minutos. Solo necesitas una <b>cuenta de Google</b> (Gmail).", C.orange)

local s1 = stepBox("Paso 1 · Abre la página de claves",
	"Toca <b>Copiar</b>, abre <b>Chrome</b> (o el navegador de tu teléfono), pega el enlace y entra. " ..
	"Inicia sesión con tu cuenta de Google. Si pide aceptar los <b>Términos de servicio</b>, acéptalos: " ..
	"la primera vez Google crea un proyecto y una clave por ti.")
linkRow(s1, "https://aistudio.google.com/apikey", 3)
new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextWrapped = true,
	Text = "Si «Abrir» no hace nada en tu ejecutor, no pasa nada: el enlace ya queda copiado, solo pégalo en Chrome.",
	TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 4, ZIndex = 43,
}, s1)

local s2 = stepBox("Paso 2 · Crea la clave",
	"Toca el botón <b>«Create API key»</b> (Crear clave de API). Si te deja elegir proyecto, escoge " ..
	"<b>«Create API key in new project»</b> (crear clave en un proyecto nuevo). " ..
	"Si ya ves una clave en la lista, puedes usar esa.\n\nSi el botón no aparece, abre directamente la lista de tus claves:")
linkRow(s2, "https://aistudio.google.com/api-keys", 3)

stepBox("Paso 3 · Copia la clave",
	"En la lista aparece tu clave: una cadena <b>larga</b> de letras y números (puede verse recortada). " ..
	"Toca el icono de <b>copiar</b> que hay a su lado, o ábrela y copia el texto completo, <b>sin espacios</b>. " ..
	"No te preocupes si no empieza por «AIza»: las claves nuevas pueden empezar distinto.")

stepBox("Paso 4 · Pégala aquí abajo",
	"Vuelve a Roblox, pega la clave en el cuadro de abajo y toca <b>Guardar</b>. " ..
	"Luego busca algo con varias palabras (por ejemplo <i>«cómo hacer pan»</i>) y verás la tarjeta " ..
	"<b>Visión general creada por IA</b> arriba de los resultados.")

local s5 = stepBox("¿Algo falla?",
	"• <b>«No tienes permiso para crear una clave»</b>: usa una cuenta Gmail personal (las de colegio o trabajo suelen bloquearlo) o crea un proyecto nuevo.\n" ..
	"• <b>Ya tienes proyectos de Google Cloud y no ves nada</b>: en AI Studio abre el menú izquierdo → Dashboard → Projects → Import projects, importa uno y vuelve a «API keys».\n" ..
	"• <b>Error de cuota o límite</b>: el plan gratis tiene un máximo por minuto y por día; espera un rato y reintenta.\n\n" ..
	"Guía oficial de Google (por si cambian los botones):", C.orange)
linkRow(s5, "https://ai.google.dev/gemini-api/docs/api-key", 3)

stepBox("Cuida tu clave",
	"Es como una contraseña: no la compartas ni la pegues en chats. Aquí se guarda solo en tu archivo <b>ClaudeBrowser.json</b> " ..
	"y se usa únicamente para llamar a Gemini. Si se filtra, bórrala en la lista de claves (enlace del Paso 2) y crea otra. " ..
	"Ten en cuenta que lo que busques se envía a Google (Gemini) para generar la respuesta.", C.red)

-- ===== zona fija de abajo: estado + cuadro de la clave + botones =====
local kstatus = new("TextLabel", {
	Position = UDim2.new(0, 16, 1, -112), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1,
	Text = "", TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42,
}, kcard)
local kbox = new("TextBox", {
	Position = UDim2.new(0, 16, 1, -92), Size = UDim2.new(1, -32, 0, 34), BackgroundColor3 = C.omni, Text = "",
	PlaceholderText = "Pega aquí tu clave de Gemini", PlaceholderColor3 = C.dim, TextColor3 = C.text, Font = Enum.Font.Gotham,
	TextSize = 12, ClearTextOnFocus = false, ClipsDescendants = true, ZIndex = 42,
}, kcard)
round(kbox, 8)
pad(kbox, 10, 0, 10, 0)
local function kBtn(txt, xs, xo, bg, fg)
	local b = new("TextButton", {
		Position = UDim2.new(xs, xo, 1, -46), Size = UDim2.new(0.5, -22, 0, 30), BackgroundColor3 = bg, Text = txt, TextColor3 = fg,
		Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false, ZIndex = 42,
	}, kcard)
	round(b, 15)
	return b
end
local kCancel = kBtn("Cancelar", 0, 16, C.hover, C.text)
local kSave = kBtn("Guardar", 0.5, 6, C.blue, Color3.fromRGB(32, 33, 36))
kCancel.Activated:Connect(function() kdlg.Visible = false end)
C.ui.openKey = function()
	kbox.Text = ""
	if data.geminiKey ~= "" then
		kstatus.Text = "Ya hay una clave guardada. Pega otra para cambiarla (o deja vacío y Guardar para borrarla)."
		kstatus.TextColor3 = Color3.fromRGB(129, 201, 149)
	else
		kstatus.Text = "Aún no hay clave guardada."
		kstatus.TextColor3 = C.dim
	end
	ksc.CanvasPosition = Vector2.new(0, 0)
	kdlg.Visible = true
end
kSave.Activated:Connect(function()
	data.geminiKey = ((kbox.Text or ""):gsub("%s", ""))
	save()
	aiCache = {}
	kdlg.Visible = false
	if cur and cur.mode == "web" and cur.url then navigate(cur, cur.url, {noPush = true}) end
end)

end

----------------------------------------------------------------- diagnóstico de imágenes
do
	local ddlg = new("Frame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Visible = false, ZIndex = 40,
	}, win)
	C.ui.bigCorner(ddlg)
	local dcard = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, -16, 0, 340),
		BackgroundColor3 = C.bar, ZIndex = 41,
	}, ddlg)
	round(dcard, 12)
	new("UISizeConstraint", {MaxSize = Vector2.new(460, 400)}, dcard)
	new("TextLabel", {
		Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -90, 0, 40), BackgroundTransparency = 1, TextWrapped = true,
		Text = "Diagnóstico de imágenes\nSi algo falla, copia el informe y envíamelo.", TextColor3 = C.text, Font = Enum.Font.GothamMedium,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42,
	}, dcard)
	local preview = new("ImageLabel", {
		Position = UDim2.new(1, -58, 0, 8), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = C.omni, Image = "",
		ScaleType = Enum.ScaleType.Fit, ZIndex = 42,
	}, dcard)
	round(preview, 8)
	local out = new("TextBox", {
		Position = UDim2.new(0, 12, 0, 58), Size = UDim2.new(1, -24, 1, -108), BackgroundColor3 = C.omni, Text = "", MultiLine = true,
		TextWrapped = true, TextEditable = false, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, ZIndex = 42,
	}, dcard)
	round(out, 8)
	pad(out, 8, 6, 8, 6)
	local function dBtn(txt, xs, xo, bg, fg)
		local b = new("TextButton", {
			Position = UDim2.new(xs, xo, 1, -40), Size = UDim2.new(0.5, -18, 0, 30), BackgroundColor3 = bg, Text = txt, TextColor3 = fg,
			Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false, ZIndex = 42,
		}, dcard)
		round(b, 15)
		return b
	end
	local dClose = dBtn("Cerrar", 0, 12, C.hover, C.text)
	local dCopy = dBtn("Copiar informe", 0.5, 6, C.blue, Color3.fromRGB(32, 33, 36))
	dClose.Activated:Connect(function() ddlg.Visible = false end)
	local lines = {}
	local function add(s)
		lines[#lines + 1] = s
		out.Text = table.concat(lines, "\n")
	end
	dCopy.Activated:Connect(function()
		local ok = C.ui.copyText and C.ui.copyText(table.concat(lines, "\n"))
		dCopy.Text = ok and "¡Copiado!" or "Sin portapapeles"
		task.delay(1.6, function()
			if dCopy.Parent then dCopy.Text = "Copiar informe" end
		end)
	end)
	local function hex(b)
		return (tostring(b):sub(1, 4):gsub(".", function(c) return string.format("%02X ", c:byte()) end))
	end
	C.ui.openDiag = function()
		lines = {}
		out.Text = ""
		preview.Image = ""
		ddlg.Visible = true
		task.spawn(function()
			local ok, err = pcall(function()
				add("writefile: " .. (writefile and "sí" or "NO"))
				add("getcustomasset/getsynasset: " .. (C.ui.getAsset and "sí" or "NO"))
				add("request: " .. (reqFn and "sí" or "NO (se usará HttpGet)"))
				add("Imágenes activadas en el script: " .. (canImg and "sí" or "NO"))
				add("Motor JS externo: " .. tostring(C.jsx.status))
				add("Descargando el logo…")
				local code, body = fetch(LOGO_URL)
				if type(body) == "string" then
					add("HTTP " .. tostring(code) .. " · " .. #body .. " bytes · cabecera " .. hex(body))
				else
					add("HTTP " .. tostring(code) .. " · sin cuerpo: " .. tostring(body))
				end
				local b, ext = fetchImageBody(LOGO_URL)
				add("Imagen válida (PNG/JPG): " .. (b and ("sí, " .. tostring(ext)) or "NO"))
				if b and writefile and C.ui.getAsset then
					writefile("cb_diag." .. ext, b)
					add("isfile tras escribir: " .. tostring(isfile and isfile("cb_diag." .. ext)))
					local ok2, asset = pcall(C.ui.getAsset, "cb_diag." .. ext)
					add("getcustomasset: " .. (ok2 and tostring(asset) or ("ERROR " .. tostring(asset))))
					if ok2 and asset then
						preview.Image = asset
						task.wait(2)
						add("ImageLabel cargada: " .. tostring(preview.IsLoaded))
					end
				end
				add("Fin del diagnóstico.")
			end)
			if not ok then add("Error en la prueba: " .. tostring(err)) end
		end)
	end
end

----------------------------------------------------------------- menú
local menu = new("Frame", {
	Position = UDim2.new(1, -230, 0, 72), Size = UDim2.new(0, 220, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = C.bar, Visible = false, ZIndex = 20,
}, win)
round(menu, 12)
new("UIStroke", {Color = Color3.fromRGB(95, 99, 104)}, menu)
new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, menu)
pad(menu, 6, 6, 6, 6)
local darkItem
local function menuItem(label, order, fn)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.hover, BackgroundTransparency = 1, Text = "  " .. label,
		TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
		LayoutOrder = order, ZIndex = 21,
	}, menu)
	round(b, 8)
	hoverFx(b, 1, 0.3)
	b.Activated:Connect(function()
		menu.Visible = false
		fn(b)
	end)
	return b
end
menuItem("Nueva pestaña", 1, function() newTab() end)
menuItem("Buscar imágenes", 2, function() newTab("about:images?q=") end)
menuItem("Historial", 3, function() newTab("about:history") end)
menuItem("Ver código fuente", 4, function()
	if cur and (cur.url or ""):match("^https?://") then newTab("view-source:" .. cur.url) end
end)
darkItem = menuItem("", 5, function()
	data.darkPage = not data.darkPage
	save()
	trIconUrlLoaded = nil
	refreshTrBtn()
	if cur then showTab(cur) end
end)
trItem = menuItem("", 6, function()
	data.translate = not data.translate
	save()
	refreshTrBtn()
	if cur then
		if data.translate then applyTranslation(cur) else updateTrBar() end
	end
end)
langItem = menuItem("", 7, function()
	cycleLang()
	data.translate = true
	save()
	refreshTrBtn()
	if cur then
		-- Forzar re-traducción al nuevo idioma
		cur.trBlocks, cur.trLangApplied = nil, nil
		applyTranslation(cur, true)
	end
end)
menuItem("Mostrar original (deshacer)", 8, function()
	showOriginal()
end)
menuItem("Rehacer traducción", 9, function()
	redoTranslate()
end)
refreshTrMenu()
menuItem("Clave de Gemini (tutorial)", 10, function()
	C.ui.openKey()
end)
menuItem("Borrar favoritos", 11, function()
	data.bookmarks = {}
	save()
	rebuildBookmarks()
	updateChrome()
end)
menuItem("Diagnóstico de imágenes", 12, function()
	C.ui.openDiag()
end)
btnMenu.Activated:Connect(function()
	darkItem.Text = data.darkPage and "  Página en modo claro" or "  Página en modo oscuro"
	refreshTrMenu()
	menu.Visible = not menu.Visible
end)
page.InputBegan:Connect(function(i)
	if menu.Visible and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		menu.Visible = false
	end
end)

----------------------------------------------------------------- botones de navegación
btnBack.Activated:Connect(function()
	if cur and cur.hi > 1 then
		cur.hi -= 1
		navigate(cur, cur.hist[cur.hi], {noPush = true})
	end
end)
btnFwd.Activated:Connect(function()
	if cur and cur.hi < #cur.hist then
		cur.hi += 1
		navigate(cur, cur.hist[cur.hi], {noPush = true})
	end
end)
btnReload.Activated:Connect(function()
	if cur and cur.url then navigate(cur, cur.url, {noPush = true}) end
end)
omniBox.FocusLost:Connect(function(enter)
	if enter then
		local u = toURL(omniBox.Text)
		if u then navigate(cur, u) else updateChrome() end
	else
		updateChrome()
	end
end)

----------------------------------------------------------------- minimizar / maximizar / cerrar
local bubble = new("TextButton", {
	Position = UDim2.fromOffset(20, 110), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = C.orange, Text = "C",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 22, Visible = false, AutoButtonColor = false,
}, gui)
round(bubble, 23)
do
	local bubbleStroke = new("UIStroke", {Color = Color3.new(1, 1, 1), Transparency = 0.7, Thickness = 1.5}, bubble)
local bubbleImg = new("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ImageTransparency = 1}, bubble)
getImage(C.ui.ICON.chrome, function(c)
	if c and bubbleImg.Parent then
		bubbleImg.Image = c.asset
		bubbleImg.ImageTransparency = 0
		bubble.Text = ""
		bubble.BackgroundTransparency = 1
		bubbleStroke.Transparency = 1
	end
end)
end
local bubbleDrag = makeDraggable(bubble, bubble)
bubble.Activated:Connect(function()
	if bubbleDrag.moved then return end
	bubble.Visible = false
	win.Visible = true
end)
btnMin.Activated:Connect(function()
	win.Visible = false
	bubble.Visible = true
end)

local prevPos, prevSize
btnMax.Activated:Connect(function()
	if not maxed then
		prevPos, prevSize = win.Position, win.Size
		win.Position, win.Size = UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0)
		maxed = true
	else
		win.Position, win.Size = prevPos, prevSize
		maxed = false
	end
	grip.Visible = not maxed
	for _, u in ipairs(C.ui.corners) do
		u.CornerRadius = UDim.new(0, maxed and 0 or C.ui.rad)
	end
end)

local dlg = new("Frame", {
	Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Visible = false, ZIndex = 40,
}, win)
C.ui.bigCorner(dlg)
local card = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 270, 0, 112),
	BackgroundColor3 = C.bar, ZIndex = 41,
}, dlg)
round(card, 12)
new("TextLabel", {
	Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -32, 0, 44), BackgroundTransparency = 1,
	Text = "¿Cerrar Claude Browser?\nSe perderán las pestañas abiertas.",
	TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42,
}, card)
local function dlgBtn(txt, x, bg, fg)
	local b = new("TextButton", {
		Position = UDim2.new(0, x, 1, -42), Size = UDim2.new(0, 112, 0, 30), BackgroundColor3 = bg, Text = txt, TextColor3 = fg,
		Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false, ZIndex = 42,
	}, card)
	round(b, 15)
	return b
end
local dCancel = dlgBtn("Cancelar", 16, C.hover, C.text)
local dOk = dlgBtn("Cerrar", 142, C.red, Color3.new(1, 1, 1))
btnClose.Activated:Connect(function() dlg.Visible = true end)
dCancel.Activated:Connect(function() dlg.Visible = false end)
dOk.Activated:Connect(function() gui:Destroy() end)

----------------------------------------------------------------- arranque
local lastW = 0
win:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	local w = win.AbsoluteSize.X
	if math.abs(w - lastW) > 4 then
		lastW = w
		renderTabs()
	end
end)
rebuildBookmarks()
newTab()

]====],
}

POSTS[#POSTS + 1] = {
	Title = "Rueda de Emotes", File = "Emoteliphers.lua", Icon = "💃", Tag = "Emotes",
	Description = "Rueda de 8 espacios con buscador de emotes, favoritos y paquetes de animación con vista previa.",
	Code = [====[
-- Cargador de emotes (rueda de 8 espacios)
local Players = game:GetService("Players")
local AvatarEditorService = game:GetService("AvatarEditorService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local LP = Players.LocalPlayer

local BASE = "https://raw.githubusercontent.com/hernapepellote2011-star/Icon-emote/main/"
local FOLDER = "EmoteWheel"
local TRANSPARENCIA = 0.35 -- rueda (0 = opaco, 1 = invisible)
local TRANS_FONDO = 0.5    -- fondos de botones y textbox
local TRANS_ICONO = 0.25   -- iconos, miniaturas y texto

---------------------------------------------------------------- Imágenes
-- Texturas de Roblox: respaldo automático si la imagen de GitHub no carga
local ARCHIVOS = {
	rueda = "Image.png",
	buscar = "Search.png",
	actualizar = "Actualice.png",
	mini = "1797900697895.png",
	mochila = "1797901723715.png",
	mundo = "file_00000000f3648212a484ac0d6048a575.png",
	nofav = "file_00000000ad3c8212acddd858d549672c.png",
	fav = "1797990148234.png",
	volver = "1797992471289.png",
	sinc = "Sincronize.png",
}
local IDS = {
	rueda = "106410750629723",
	buscar = "100102451968453",
	actualizar = "98662001090714",
	mini = "76158201020773",
	mochila = "120219077891386",
	mundo = "74462493979665",
	nofav = "124061709887201",
	fav = "102330078441235",
	volver = "113584577805426",
	sinc = "75942523200708",
}

local URLS = {
	BASE,
	"https://github.com/hernapepellote2011-star/Icon-emote/raw/main/",
}

local function esPNG(data)
	return type(data) == "string" and data:sub(2, 4) == "PNG"
end

local function descargar(archivo)
	local motivo = "sin respuesta"
	local pedir = request or http_request or (http and http.request)
	for _, base in ipairs(URLS) do
		local ok, data = pcall(function() return game:HttpGet(base .. archivo) end)
		if ok and esPNG(data) then return data end
		motivo = "HttpGet: " .. tostring(data):sub(1, 60)
		if pedir then
			local ok2, r = pcall(pedir, { Url = base .. archivo, Method = "GET" })
			if ok2 and r and esPNG(r.Body) then return r.Body end
			motivo = motivo .. " | request: " .. tostring(ok2 and r and r.StatusCode or r):sub(1, 60)
		end
	end
	return nil, motivo
end

local function cargarImagen(archivo)
	local ok, asset = pcall(function()
		local aAsset = getcustomasset or getsynasset
		local ruta = FOLDER .. "_" .. archivo
		local guardado = false
		pcall(function() guardado = isfile(ruta) and esPNG(readfile(ruta)) end)
		if not guardado then
			local data, motivo = descargar(archivo)
			assert(data, motivo)
			writefile(ruta, data)
		end
		return aAsset(ruta)
	end)
	if ok and type(asset) == "string" and asset ~= "" then return asset end
	warn("[EmoteWheel] " .. archivo .. ": " .. tostring(asset))
	return nil
end

-- La interfaz arranca con las texturas de Roblox para que nunca salga vacía
local IMG = {}
for nombre, id in pairs(IDS) do IMG[nombre] = "rbxassetid://" .. id end

---------------------------------------------------------------- Interfaz
local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = padre
	return o
end

local function redondear(obj, radio)
	crear("UICorner", { CornerRadius = radio or UDim.new(1, 0) }, obj)
end

local entorno = (getgenv and getgenv()) or _G
if entorno.EmoteWheelCerrar then pcall(entorno.EmoteWheelCerrar) end

local gui = crear("ScreenGui", {
	Name = "EmoteWheel",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 50,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, (gethui and gethui()) or game:GetService("CoreGui"))

local menu = crear("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.52),
	Size = UDim2.fromScale(0.9, 0.64),
	BackgroundTransparency = 1,
}, gui)
crear("UIAspectRatioConstraint", { AspectRatio = 1920 / 1846 }, menu)

local rueda = crear("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = IMG.rueda,
	ImageTransparency = TRANSPARENCIA,
}, menu)

local barra = crear("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.01),
	Size = UDim2.fromScale(1.15, 0.11),
	BackgroundTransparency = 1,
}, menu)
crear("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0.012, 0),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, barra)

local caja = crear("TextBox", {
	LayoutOrder = 1,
	Size = UDim2.fromScale(0.3, 0.9),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = TRANS_FONDO,
	TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = TRANS_ICONO,
	PlaceholderText = "Buscar emote...",
	Text = "",
	TextScaled = true,
	Font = Enum.Font.Gotham,
	ClearTextOnFocus = false,
}, barra)
redondear(caja, UDim.new(0.3, 0))
crear("UIPadding", {
	PaddingLeft = UDim.new(0.04, 0), PaddingRight = UDim.new(0.04, 0),
	PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0),
}, caja)

local function botonIcono(orden, imagen)
	local b = crear("ImageButton", {
		LayoutOrder = orden,
		Size = UDim2.fromScale(0.9, 0.9),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = TRANS_FONDO,
		AutoButtonColor = true,
	}, barra)
	redondear(b)
	crear("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.68, 0.68),
		BackgroundTransparency = 1,
		Image = imagen,
		ImageTransparency = TRANS_ICONO,
		ScaleType = Enum.ScaleType.Fit,
	}, b)
	return b
end

local btnBuscar = botonIcono(2, IMG.buscar)
local btnActualizar = botonIcono(3, IMG.actualizar)
local btnGlobal = botonIcono(4, IMG.mundo)
local btnMochila = botonIcono(5, IMG.mochila)
local btnFavoritos = botonIcono(6, IMG.nofav)
local btnSinc = botonIcono(7, IMG.sinc)

-- Botón con emoji (paquetes de animación)
local function botonTexto(orden, simbolo)
	local b = crear("TextButton", {
		LayoutOrder = orden,
		Size = UDim2.fromScale(0.9, 0.9),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = TRANS_FONDO,
		AutoButtonColor = true,
		Text = simbolo,
		TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = TRANS_ICONO,
		Font = Enum.Font.GothamBold,
	}, barra)
	redondear(b)
	crear("UIPadding", {
		PaddingLeft = UDim.new(0.2, 0), PaddingRight = UDim.new(0.2, 0),
		PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0),
	}, b)
	return b
end
local btnPaquetes = botonTexto(8, "📦")

local estado = crear("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 1.065),
	Size = UDim2.fromScale(0.9, 0.045),
	BackgroundTransparency = 1,
	TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = TRANS_ICONO,
	TextStrokeTransparency = 0.7,
	TextScaled = true,
	Font = Enum.Font.GothamMedium,
	Text = "Cargando emotes...",
}, menu)

-- Paginación:  <  Página  >
local function botonPagina(texto, x)
	local b = crear("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(x, 0.975),
		Size = UDim2.fromScale(0.14, 0.085),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = TRANS_FONDO,
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = TRANS_ICONO,
		TextScaled = true,
		Font = Enum.Font.GothamBold,
		Text = texto,
	}, menu)
	redondear(b, UDim.new(0.3, 0))
	return b
end
local btnAnterior = botonPagina("<", 0.28)
local btnSiguiente = botonPagina(">", 0.72)
local numero = crear("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.99),
	Size = UDim2.fromScale(0.26, 0.055),
	BackgroundTransparency = 1,
	TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = TRANS_ICONO,
	TextStrokeTransparency = 0.7,
	TextScaled = true,
	Font = Enum.Font.GothamBold,
	Text = "",
}, menu)

-- Los 8 espacios: centrados entre cada par de líneas (cada 45 grados)
local espacios = {}
for i = 1, 8 do
	local a = math.rad((i - 1) * 45)
	local b = crear("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.499 + 0.302 * math.sin(a), 0.4995 - 0.314 * math.cos(a)),
		Size = UDim2.fromScale(0.135, 0.14),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ImageTransparency = TRANS_ICONO,
		Visible = false,
	}, menu)
	crear("UIAspectRatioConstraint", { AspectRatio = 1 }, b)
	redondear(b, UDim.new(0.2, 0))
	espacios[i] = b
end

-- Las dos estrellas vienen con márgenes distintos: esto las iguala
local function pintarEstrella(etiqueta, esFavorito)
	etiqueta.Image = esFavorito and IMG.fav or IMG.nofav
	etiqueta.Size = esFavorito and UDim2.fromScale(1.024, 1.078) or UDim2.fromScale(1, 1)
	etiqueta.Position = esFavorito and UDim2.fromScale(0.497, 0.491) or UDim2.fromScale(0.5, 0.5)
end

local function crearEstrella(padre)
	local marco = crear("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
		BackgroundTransparency = 1,
	}, padre)
	return crear("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ImageTransparency = 0.1,
		ZIndex = 2,
	}, marco)
end

local estrellas = {}
for i = 1, 8 do
	local a = math.rad((i - 1) * 45)
	local boton = crear("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.499 + 0.395 * math.sin(a), 0.4995 - 0.411 * math.cos(a)),
		Size = UDim2.fromScale(0.068, 0.0707),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = TRANS_FONDO,
		ZIndex = 3,
		Visible = false,
	}, menu)
	redondear(boton)
	estrellas[i] = { boton = boton, icono = crearEstrella(boton) }
end

local estrellaBarra = btnFavoritos:FindFirstChildOfClass("ImageLabel")
estrellaBarra:Destroy()
estrellaBarra = crearEstrella(btnFavoritos)
pintarEstrella(estrellaBarra, false)

-- Tocar el centro de la rueda la minimiza
local centro = crear("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.499, 0.4995),
	Size = UDim2.fromScale(0.39, 0.406),
	BackgroundTransparency = 1,
	Text = "",
}, menu)
redondear(centro)

local bolita = crear("ImageButton", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.1895, 0.0567),
	Size = UDim2.fromOffset(44, 44),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0,
	AutoButtonColor = false,
	ZIndex = 5,
}, gui)
redondear(bolita)
crear("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.72, 0.72),
	BackgroundTransparency = 1,
	Image = IMG.mini,
	ScaleType = Enum.ScaleType.Fit,
}, bolita)

-- Límites para que los botones de Roblox no tapen la bolita
local function limitarX(x)
	local ancho = gui.AbsoluteSize.X
	if ancho <= 0 then return x end
	local minimo, maximo = ancho * 0.18, ancho * 0.82
	pcall(function()
		local libre = GuiService.TopbarInset -- zona libre de la barra superior
		if libre.Width > 60 then minimo, maximo = libre.Min.X, libre.Max.X end
	end)
	minimo = minimo + 24
	return math.clamp(x * ancho, minimo, math.max(minimo, maximo - 24)) / ancho
end

local function moverBolita(x)
	bolita.Position = UDim2.fromScale(limitarX(x), 0.0567) -- Y nunca cambia
end

-- Arrastrable solo en X
local arrastre, inicioX, inicioEscala, seMovio = nil, 0, 0, false
bolita.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastre, inicioX, inicioEscala, seMovio = input, input.Position.X, bolita.Position.X.Scale, false
	end
end)
local alMover = UserInputService.InputChanged:Connect(function(input)
	if not arrastre then return end
	local esToque = input == arrastre
	local esMouse = arrastre.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement
	if not (esToque or esMouse) then return end
	local dx = input.Position.X - inicioX
	if math.abs(dx) > 8 then seMovio = true end
	if seMovio then moverBolita(inicioEscala + dx / gui.AbsoluteSize.X) end
end)
local alSoltar = UserInputService.InputEnded:Connect(function(input)
	if arrastre and input.UserInputType == arrastre.UserInputType then arrastre = nil end
end)

local function abrir(si)
	menu.Visible = si -- la bolita nunca se oculta
end

local cancelarSeleccion = function() end

-- Capa invisible detrás del menú: tocar fuera de él lo cierra
local fondo = crear("TextButton", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	ZIndex = 0,
}, gui)
menu:GetPropertyChangedSignal("Visible"):Connect(function()
	fondo.Visible = menu.Visible
end)

local function dentroDelMenu(punto)
	local pos, tam = menu.AbsolutePosition, menu.AbsoluteSize
	local x, y = (punto.X - pos.X) / tam.X, (punto.Y - pos.Y) / tam.Y
	local enRueda = ((x - 0.499) / 0.435) ^ 2 + ((y - 0.4995) / 0.452) ^ 2 <= 1
	local enBarra = x >= -0.09 and x <= 1.09 and y >= -0.11 and y <= 0.02
	local enPaginas = x >= 0.2 and x <= 0.8 and y >= 0.97 and y <= 1.11
	return enRueda or enBarra or enPaginas
end

fondo.Activated:Connect(function(input)
	if input and dentroDelMenu(input.Position) then return end
	abrir(false)
end)

task.defer(function()
	task.wait(0.2) -- espera a que la pantalla tenga tamaño
	if gui.Parent then moverBolita(bolita.Position.X.Scale) end
end)
centro.Activated:Connect(function() abrir(false) end)
bolita.Activated:Connect(function()
	if seMovio then seMovio = false return end -- fue un arrastre, no un toque
	if cancelarSeleccion() then return abrir(true) end
	abrir(not menu.Visible) -- abre y cierra
end)

---------------------------------------------------------------- Reproducir
local pista, vigia
local sincToken = 0
local cacheAnim = {}

local function detener()
	sincToken = sincToken + 1
	if vigia then vigia:Disconnect() vigia = nil end
	if pista then pcall(function() pista:Stop(0.15) end) pista = nil end
end

local function cargarPista(humanoid, emote)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator then
		local ok, track = pcall(function()
			local anim = cacheAnim[emote.id]
			if not anim then
				for _, obj in ipairs(game:GetObjects("rbxassetid://" .. emote.id)) do
					if obj:IsA("Animation") then anim = obj break end
				end
				cacheAnim[emote.id] = anim
			end
			local t = animator:LoadAnimation(anim)
			t.Priority = Enum.AnimationPriority.Action
			t:Play(0.1)
			return t
		end)
		if ok and track then return track end
	end

	-- Método oficial de Roblox como respaldo
	local ok, track = pcall(function()
		local desc = humanoid:FindFirstChildOfClass("HumanoidDescription")
		pcall(function() desc:AddEmote(emote.name, emote.id) end)
		local exito, t = humanoid:PlayEmoteAndGetAnimTrackById(emote.id)
		assert(exito, "el juego no permitió el emote")
		return t
	end)
	if ok then return track, true end
	return nil
end

-- Se detiene al caminar o saltar
local function vigilar(humanoid)
	local inicio = os.clock()
	vigia = RunService.Heartbeat:Connect(function()
		if os.clock() - inicio < 0.3 then return end
		if humanoid.MoveDirection.Magnitude > 0.1 or humanoid.Jump or humanoid.Health <= 0 then
			detener()
		end
	end)
end

local function reproducir(emote)
	local char = LP.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		estado.Text = "Estos emotes necesitan un avatar R15"
		abrir(true)
		return
	end
	detener()
	local track = cargarPista(humanoid, emote)
	if not track then
		estado.Text = "No se pudo reproducir: " .. emote.name
		abrir(true)
		return
	end
	pista = track
	vigilar(humanoid)
end

---------------------------------------------------------------- Mostrar emotes
local lista, indice, paginas = {}, 1, nil
local generacion = 0 -- descarta búsquedas viejas
local vista, ultimaBusqueda = "aleatorios", ""

-- Favoritos guardados en: favorite emotes/.config.json
local CARPETA_FAV = "favorite emotes"
local RUTAS_FAV = { CARPETA_FAV .. "/.config.json", CARPETA_FAV .. "/config.json" } -- la 2a si Delta no admite el punto
local favoritos = {}

local function leerFavoritos()
	for _, ruta in ipairs(RUTAS_FAV) do
		local ok, datos = pcall(function()
			assert(isfile(ruta))
			return HttpService:JSONDecode(readfile(ruta))
		end)
		if ok and type(datos) == "table" then
			favoritos = {}
			for _, e in ipairs(datos) do
				if type(e) == "table" and tonumber(e.id) then
					table.insert(favoritos, { id = tonumber(e.id), name = tostring(e.name) })
				end
			end
			return
		end
	end
end

local function guardarFavoritos()
	pcall(function()
		if not isfolder(CARPETA_FAV) then makefolder(CARPETA_FAV) end
	end)
	local texto = HttpService:JSONEncode(favoritos)
	for _, ruta in ipairs(RUTAS_FAV) do
		if pcall(writefile, ruta, texto) then return true end
	end
	return false
end

local function posicionFavorito(id)
	for i, e in ipairs(favoritos) do
		if e.id == id then return i end
	end
end

leerFavoritos()

local abrirEditor, cerrarEditor -- editor de paquetes (se define más abajo)

local function pintarFavoritos()
	for i, b in ipairs(espacios) do
		local e = lista[b:GetAttribute("Indice") or 0]
		estrellas[i].boton.Visible = e ~= nil and not e.paquete
		if e then pintarEstrella(estrellas[i].icono, posicionFavorito(e.id) ~= nil) end
	end
	pintarEstrella(estrellaBarra, vista == "favoritos")
end

local function mostrar()
	if cerrarEditor then cerrarEditor() end
	caja.PlaceholderText = (vista == "paquetes") and "Buscar paquete..." or "Buscar emote..."
	for i, b in ipairs(espacios) do
		local e = lista[indice + i - 1]
		b:SetAttribute("Indice", e and (indice + i - 1) or 0)
		b.Visible = e ~= nil
		local tipo = (e and e.paquete) and "BundleThumbnail" or "Asset"
		b.Image = e and ("rbxthumb://type=" .. tipo .. "&id=" .. e.id .. "&w=150&h=150") or ""
	end
	local actual = math.floor((indice - 1) / 8) + 1
	local total = math.max(1, math.ceil(#lista / 8))
	local hayMas = paginas and not paginas.IsFinished
	numero.Text = actual .. " / " .. total .. (hayMas and "+" or "")
	pintarFavoritos()
end

for _, b in ipairs(espacios) do
	b.Activated:Connect(function()
		local e = lista[b:GetAttribute("Indice")]
		if not e then return end
		if e.paquete then
			task.spawn(abrirEditor, e)
			return
		end
		abrir(false)
		estado.Text = e.name
		task.spawn(reproducir, e)
	end)
end

local function mezclar(t)
	for i = #t, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end

local function convertir(items)
	local r, vistos = {}, {}
	for _, it in ipairs(items) do
		local id = it.Id or it.AssetId
		if id and not vistos[id] then
			vistos[id] = true
			table.insert(r, { id = id, name = it.Name or tostring(id), paquete = (tostring(it.ItemType) == "Bundle") or nil })
		end
	end
	return r
end

local function consultar(palabra, orden, fueraDeVenta)
	local ok, res, pags = pcall(function()
		local p = CatalogSearchParams.new()
		p.SearchKeyword = palabra
		p.AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
		pcall(function() p.SortType = Enum.CatalogSortType[orden] end)
		pcall(function() p.IncludeOffSale = fueraDeVenta end)
		pcall(function() p.Limit = 30 end)
		local c = AvatarEditorService:SearchCatalog(p)
		return convertir(c:GetCurrentPage()), c
	end)
	if ok then return res, pags end
	warn("[EmoteWheel] Catálogo: " .. tostring(res))
	return {}, nil
end

local ORDENES = { "Relevance", "MostFavorited", "Bestselling", "RecentlyCreated" }

local function aleatorios(gen)
	local res, pags = consultar("", ORDENES[math.random(2, #ORDENES)], false)
	if #res == 0 then res, pags = consultar("dance", "Relevance", true) end
	-- Avanza algunas páginas para que no salgan siempre los mismos
	if pags then
		for _ = 1, math.random(0, 3) do
			if gen ~= generacion or pags.IsFinished then break end
			local ok = pcall(function() pags:AdvanceToNextPageAsync() end)
			if not ok then break end
			for _, e in ipairs(convertir(pags:GetCurrentPage())) do table.insert(res, e) end
		end
	end
	return mezclar(res), pags
end

local function cargarAleatorios(mensaje)
	generacion = generacion + 1
	local gen = generacion
	estado.Text = "Cargando emotes..."
	local res, pags = aleatorios(gen)
	if gen ~= generacion then return end
	if #res == 0 then
		estado.Text = "El catálogo no respondió, toca actualizar"
		return
	end
	lista, indice, paginas = res, 1, pags
	mostrar()
	estado.Text = mensaje or "Emotes aleatorios"
end

---------------------------------------------------------------- Búsqueda con filtros
local TRADUCCION = {
	baile = "dance", bailar = "dance", saludo = "wave", saludar = "wave",
	risa = "laugh", reir = "laugh", llorar = "cry", triste = "sad",
	sentado = "sit", sentarse = "sit", dormir = "sleep", correr = "run",
	saltar = "jump", aplauso = "clap", aplaudir = "clap", beso = "kiss",
	amor = "love", corazon = "heart", pelea = "fight", volar = "fly",
	feliz = "happy", enojado = "angry", pose = "pose", gato = "cat",
	perro = "dog", zombi = "zombie", robot = "robot", meme = "meme",
}

local function normalizar(s)
	s = s:lower()
	for con, sin in pairs({ ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ñ"] = "n",
		["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ñ"] = "n" }) do
		s = s:gsub(con, sin)
	end
	return (s:gsub("[^%w%s]", " "):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
end

local function variantes(texto)
	local v, vistos = {}, {}
	local function add(s)
		if s and #s >= 2 and not vistos[s] then
			vistos[s] = true
			table.insert(v, s)
		end
	end
	local limpio = normalizar(texto)
	add(texto)
	add(limpio)
	local traducidas = {}
	for palabra in limpio:gmatch("%S+") do
		table.insert(traducidas, TRADUCCION[palabra] or palabra)
	end
	add(table.concat(traducidas, " "))
	for _, p in ipairs(traducidas) do add(p) end
	for _, p in ipairs(traducidas) do
		if #p > 4 then add(p:sub(1, 4)) end
	end
	return v
end

local function buscar()
	local texto = caja.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if texto == "" then return cargarAleatorios() end
	generacion = generacion + 1
	local gen = generacion
	estado.Text = "Buscando..."

	-- Filtro 0: si es un ID numérico, se carga ese emote
	if texto:match("^%d+$") then
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(texto)) end)
		if gen ~= generacion then return end
		if ok and info.AssetTypeId == 61 then
			lista, indice, paginas = { { id = tonumber(texto), name = info.Name } }, 1, nil
			mostrar()
			estado.Text = info.Name
			return
		end
	end

	-- Filtros 1..n: texto exacto, sin acentos, traducido, palabra por palabra, prefijo
	for _, palabra in ipairs(variantes(texto)) do
		for _, fuera in ipairs({ false, true }) do
			local res, pags = consultar(palabra, "Relevance", fuera)
			if gen ~= generacion then return end
			if #res > 0 then
				lista, indice, paginas = res, 1, pags
				mostrar()
				estado.Text = "Resultados para \"" .. palabra .. "\""
				return
			end
		end
	end

	-- Último filtro: nunca dejar la rueda vacía
	cargarAleatorios("Sin resultados para \"" .. texto .. "\", mostrando otros")
end

local cargandoMas = false

-- Trae la siguiente tanda del catálogo y la añade al final de la lista
local function traerMas(gen)
	local pags = paginas
	local ok = pcall(function() pags:AdvanceToNextPageAsync() end)
	if not ok or gen ~= generacion then return false end
	local vistos = {}
	for _, e in ipairs(lista) do vistos[e.id] = true end
	for _, e in ipairs(convertir(pags:GetCurrentPage())) do
		if not vistos[e.id] then
			if vista == "paquetes" then e.paquete = true end
			table.insert(lista, e)
		end
	end
	return true
end

local function siguiente()
	if cargandoMas or #lista == 0 then return end
	local nuevo = indice + 8
	local gen = generacion
	cargandoMas = true
	-- Completa la próxima página antes de mostrarla
	while paginas and not paginas.IsFinished and #lista < nuevo + 7 do
		if not traerMas(gen) then break end
	end
	cargandoMas = false
	if gen ~= generacion then return end
	indice = (nuevo <= #lista) and nuevo or 1
	mostrar()
end

local function anterior()
	if cargandoMas or #lista == 0 then return end
	if indice > 8 then
		indice = indice - 8
	else
		indice = math.floor((#lista - 1) / 8) * 8 + 1
	end
	mostrar()
end

---------------------------------------------------------------- Mis emotes
local function leerInventario()
	local c = AvatarEditorService:GetInventory({ Enum.AvatarAssetType.EmoteAnimation })
	local items = {}
	while true do
		for _, it in ipairs(c:GetCurrentPage()) do table.insert(items, it) end
		if c.IsFinished then break end
		c:AdvanceToNextPageAsync()
	end
	return convertir(items)
end

local function pedirPermiso()
	local resultado
	local conexion = AvatarEditorService.PromptAllowInventoryReadAccessCompleted:Connect(function(r)
		resultado = r
	end)
	menu.Visible = false -- para que no tape la ventana de Roblox
	local ok = pcall(function() AvatarEditorService:PromptAllowInventoryReadAccess() end)
	local limite = os.clock() + 30
	while ok and not resultado and os.clock() < limite do task.wait(0.1) end
	conexion:Disconnect()
	abrir(true)
	return resultado == Enum.AvatarPromptResult.Success
end

local function emotesEquipados()
	local items = {}
	pcall(function()
		local desc = LP.Character.Humanoid:FindFirstChildOfClass("HumanoidDescription")
		for nombre, ids in pairs(desc:GetEmotes()) do
			table.insert(items, { Id = ids[1], Name = nombre })
		end
	end)
	return convertir(items)
end

local pidiendo = false
local function misEmotes()
	if pidiendo then return end
	pidiendo = true
	generacion = generacion + 1
	local gen = generacion
	estado.Text = "Leyendo tus emotes..."

	local ok, res = pcall(leerInventario)
	if not ok and pedirPermiso() then
		ok, res = pcall(leerInventario)
	end
	pidiendo = false
	if gen ~= generacion then return end

	local titulo = "Tus emotes"
	if not ok then
		warn("[EmoteWheel] Inventario: " .. tostring(res))
		res = emotesEquipados()
		titulo = "Sin acceso al inventario: tus emotes equipados"
	end
	if #res == 0 then
		estado.Text = ok and "No tienes emotes en tu inventario" or "No se pudo acceder a tus emotes"
		return
	end
	lista, indice, paginas = res, 1, nil
	mostrar()
	estado.Text = titulo .. " (" .. #res .. ")"
end

---------------------------------------------------------------- Paquetes de animación (editables)
-- Botón 📦: navega paquetes de animación con miniaturas. Al tocar uno se abre un editor
-- donde marcas solo las animaciones que quieres (por ejemplo solo "Correr") y las aplicas.
local AssetService = game:GetService("AssetService")

local RANURAS = {
	{ clave = "idle",  nombre = "Quieto (idle)",   corto = "Quieto",   tipo = 51 },
	{ clave = "walk",  nombre = "Caminar (walk)",  corto = "Caminar",  tipo = 55 },
	{ clave = "run",   nombre = "Correr (run)",    corto = "Correr",   tipo = 53 },
	{ clave = "jump",  nombre = "Saltar (jump)",   corto = "Saltar",   tipo = 52 },
	{ clave = "fall",  nombre = "Caer (fall)",     corto = "Caer",     tipo = 50 },
	{ clave = "climb", nombre = "Trepar (climb)",  corto = "Trepar",   tipo = 48 },
	{ clave = "swim",  nombre = "Nadar (swim)",    corto = "Nadar",    tipo = 54 },
}
local originales = setmetatable({}, { __mode = "k" }) -- Animation -> AnimationId original
local aplicadas = {}  -- ranura -> animaciones; se vuelven a poner cuando reapareces
local cacheIds, cachePaq = {}, {}
local ed, edToken, aplicando = nil, 0, false

-- Lee las animaciones que hay dentro de un asset del paquete
local function idsDeAsset(assetId)
	if cacheIds[assetId] then return cacheIds[assetId] end
	local res = {}
	local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. assetId) end)
	if ok and objs then
		for _, o in ipairs(objs) do
			if o:IsA("Animation") and o.AnimationId ~= "" then
				table.insert(res, { n = o.Name, id = o.AnimationId })
			end
			for _, d in ipairs(o:GetDescendants()) do
				if d:IsA("Animation") and d.AnimationId ~= "" then
					table.insert(res, { n = d.Name, id = d.AnimationId })
				end
			end
		end
	end
	table.sort(res, function(a, b) return a.n < b.n end)
	if #res > 0 then cacheIds[assetId] = res end
	return res
end

-- Contenido de un paquete: lista de { id, name }
local function detallesPaquete(id)
	if cachePaq[id] then return cachePaq[id] end
	local items
	local ok, det = pcall(function() return AssetService:GetBundleDetailsAsync(id) end)
	if ok and type(det) == "table" and det.Items then
		items = det.Items
	else
		local ok2, d2 = pcall(function() return AvatarEditorService:GetItemDetails(id, Enum.AvatarItemType.Bundle) end)
		if ok2 and type(d2) == "table" then items = d2.BundledItems end
	end
	local res = {}
	for _, it in ipairs(items or {}) do
		if (it.Type == nil or it.Type == "Asset") and tonumber(it.Id) then
			table.insert(res, { id = tonumber(it.Id), name = it.Name or tostring(it.Id) })
		end
	end
	if #res > 0 then cachePaq[id] = res end
	return res
end

-- A qué animación de movimiento corresponde cada pieza (por tipo de asset; si falla, por nombre)
local function claveDeItem(it)
	local ok, info = pcall(function() return MarketplaceService:GetProductInfo(it.id) end)
	if ok and type(info) == "table" then
		for _, r in ipairs(RANURAS) do
			if info.AssetTypeId == r.tipo then return r.clave end
		end
	end
	local nombre = tostring(it.name or ""):lower()
	for _, r in ipairs(RANURAS) do
		if nombre:find(r.clave, 1, true) then return r.clave end
	end
	return nil
end

-- Todas las animaciones de una ranura (puede haber varias piezas)
local function animsDeGrupo(grupo)
	local todas = {}
	for _, it in ipairs(grupo) do
		for _, a in ipairs(idsDeAsset(it.id)) do table.insert(todas, a) end
	end
	table.sort(todas, function(a, b) return a.n < b.n end)
	return todas
end

-- Cambia las Animation de una carpeta del script Animate (idle, walk, run...)
local function ponerCarpeta(animate, carpeta, ids)
	local f = animate:FindFirstChild(carpeta)
	if not f or #ids == 0 then return false end
	local hijos = {}
	for _, h in ipairs(f:GetChildren()) do
		if h:IsA("Animation") then table.insert(hijos, h) end
	end
	table.sort(hijos, function(a, b) return a.Name < b.Name end)
	for i, h in ipairs(hijos) do
		if originales[h] == nil then originales[h] = h.AnimationId end
		h.AnimationId = ids[i] or ids[1]
	end
	return #hijos > 0
end

local function ponerRanura(animate, clave, anims)
	local ids, idsQuieto = {}, {}
	for _, a in ipairs(anims) do
		if clave == "swim" and a.n:lower():find("idle", 1, true) then
			table.insert(idsQuieto, a.id)
		else
			table.insert(ids, a.id)
		end
	end
	if clave == "swim" then
		if #ids == 0 then ids = idsQuieto end
		local ok = ponerCarpeta(animate, "swim", ids)
		if #idsQuieto > 0 then ok = ponerCarpeta(animate, "swimidle", idsQuieto) or ok end
		return ok
	end
	return ponerCarpeta(animate, clave, ids)
end

-- Vista previa de una animación (se detiene al caminar o saltar)
local function probarAnim(id)
	local char = LP.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then return false end
	detener()
	local ok, t = pcall(function()
		local a = Instance.new("Animation")
		a.AnimationId = id
		local track = animator:LoadAnimation(a)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play(0.15)
		return track
	end)
	if ok and t then
		pista = t
		vigilar(humanoid)
		return true
	end
	return false
end

-- Al reaparecer se vuelven a poner las animaciones elegidas
local alReaparecerPaq = LP.CharacterAdded:Connect(function(char)
	if next(aplicadas) == nil then return end
	task.spawn(function()
		local animate = char:WaitForChild("Animate", 10)
		if not animate then return end
		task.wait(1)
		for clave, anims in pairs(aplicadas) do
			pcall(ponerRanura, animate, clave, anims)
		end
	end)
end)

---- Interfaz del editor
local BLANCO = Color3.new(1, 1, 1)
local editor = crear("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.74, 0.7),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.18,
	Visible = false,
	ZIndex = 20,
}, menu)
redondear(editor, UDim.new(0, 16))
crear("UIStroke", { Color = BLANCO, Transparency = 0.75, Thickness = 1 }, editor)

local edMini = crear("ImageLabel", {
	Position = UDim2.fromScale(0.03, 0.03),
	Size = UDim2.fromScale(0.17, 0.17),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.5,
	ScaleType = Enum.ScaleType.Fit,
}, editor)
crear("UIAspectRatioConstraint", { AspectRatio = 1 }, edMini)
redondear(edMini, UDim.new(0.15, 0))

local function etiqueta(props)
	props.BackgroundTransparency = 1
	props.TextColor3 = BLANCO
	props.TextScaled = true
	props.Font = props.Font or Enum.Font.GothamMedium
	local l = crear("TextLabel", props, editor)
	crear("UITextSizeConstraint", { MaxTextSize = 22 }, l)
	return l
end

local edTitulo = etiqueta({
	Position = UDim2.fromScale(0.23, 0.03), Size = UDim2.fromScale(0.6, 0.17),
	TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Font = Enum.Font.GothamBold, Text = "",
})

local function botonEditor(props)
	props.TextColor3 = BLANCO
	props.TextScaled = true
	props.Font = props.Font or Enum.Font.GothamBold
	props.BackgroundTransparency = props.BackgroundTransparency or 0.25
	local b = crear("TextButton", props, editor)
	redondear(b, UDim.new(0, 10))
	crear("UITextSizeConstraint", { MaxTextSize = 20 }, b)
	crear("UIPadding", { PaddingTop = UDim.new(0.18, 0), PaddingBottom = UDim.new(0.18, 0),
		PaddingLeft = UDim.new(0.06, 0), PaddingRight = UDim.new(0.06, 0) }, b)
	return b
end

local edCerrar = botonEditor({
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.97, 0.03), Size = UDim2.fromScale(0.12, 0.12),
	BackgroundColor3 = Color3.fromRGB(150, 30, 30), Text = "X",
})
crear("UIAspectRatioConstraint", { AspectRatio = 1 }, edCerrar)

etiqueta({
	Position = UDim2.fromScale(0.03, 0.225), Size = UDim2.fromScale(0.6, 0.06),
	TextXAlignment = Enum.TextXAlignment.Left, Text = "Marca lo que quieras usar:",
})
local edTodas = botonEditor({
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.97, 0.215), Size = UDim2.fromScale(0.3, 0.075),
	BackgroundColor3 = Color3.fromRGB(60, 60, 60), Text = "Todas / Ninguna",
})

local lista2 = crear("ScrollingFrame", {
	Position = UDim2.fromScale(0.03, 0.3), Size = UDim2.fromScale(0.94, 0.44),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, editor)
crear("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, lista2)

local edAplicar = botonEditor({
	Position = UDim2.fromScale(0.03, 0.77), Size = UDim2.fromScale(0.46, 0.13),
	BackgroundColor3 = Color3.fromRGB(0, 130, 60), Text = "Aplicar marcadas",
})
local edRestaurar = botonEditor({
	Position = UDim2.fromScale(0.51, 0.77), Size = UDim2.fromScale(0.46, 0.13),
	BackgroundColor3 = Color3.fromRGB(150, 90, 20), Text = "Restaurar originales",
})
local edEstado = etiqueta({
	Position = UDim2.fromScale(0.03, 0.915), Size = UDim2.fromScale(0.94, 0.07), Text = "",
})

local marcas = {} -- clave -> marca visual de la fila

local function limpiarFilas()
	marcas = {}
	for _, h in ipairs(lista2:GetChildren()) do
		if h:IsA("GuiObject") then h:Destroy() end
	end
end

local function pintarMarca(clave)
	local m = marcas[clave]
	if m and ed then m.Visible = ed.sel[clave] == true end
end

local function crearFila(r, orden)
	local fila = crear("Frame", {
		Size = UDim2.new(1, -6, 0, 46), LayoutOrder = orden,
		BackgroundColor3 = BLANCO, BackgroundTransparency = 0.88,
	}, lista2)
	redondear(fila, UDim.new(0, 10))

	local toque = crear("TextButton", {
		Size = UDim2.new(0.66, 0, 1, 0), BackgroundTransparency = 1, Text = "",
	}, fila)
	local cuadro = crear("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3,
	}, toque)
	redondear(cuadro, UDim.new(0, 6))
	crear("UIStroke", { Color = BLANCO, Thickness = 1.5, Transparency = 0.3 }, cuadro)
	local marca = crear("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.6),
		BackgroundColor3 = Color3.fromRGB(0, 210, 100),
	}, cuadro)
	redondear(marca, UDim.new(0, 4))
	marcas[r.clave] = marca
	local nombre = crear("TextLabel", {
		Position = UDim2.new(0, 46, 0, 0), Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1,
		Text = r.nombre, TextColor3 = BLANCO, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamMedium,
	}, toque)
	crear("UITextSizeConstraint", { MaxTextSize = 18 }, nombre)
	crear("UIPadding", { PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0) }, nombre)

	toque.Activated:Connect(function()
		if not ed then return end
		ed.sel[r.clave] = not ed.sel[r.clave]
		pintarMarca(r.clave)
	end)

	local probar = crear("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.3, -8, 0, 32),
		BackgroundColor3 = Color3.fromRGB(40, 90, 160), BackgroundTransparency = 0.2,
		Text = "Probar", TextColor3 = BLANCO, TextScaled = true, Font = Enum.Font.GothamBold,
	}, fila)
	redondear(probar, UDim.new(0, 8))
	crear("UITextSizeConstraint", { MaxTextSize = 16 }, probar)
	crear("UIPadding", { PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0) }, probar)
	probar.Activated:Connect(function()
		local actual = ed
		if not actual then return end
		edEstado.Text = "Cargando vista previa..."
		task.spawn(function()
			local anims = animsDeGrupo(actual.grupos[r.clave])
			if actual ~= ed then return end
			if #anims == 0 then edEstado.Text = "No se pudo leer esa animación" return end
			if probarAnim(anims[1].id) then
				edEstado.Text = "Probando " .. r.corto .. " (camina o salta para parar)"
			else
				edEstado.Text = "No se pudo reproducir la vista previa"
			end
		end)
	end)
end

cerrarEditor = function()
	edToken = edToken + 1
	ed = nil
	editor.Visible = false
end

abrirEditor = function(e)
	edToken = edToken + 1
	local mi = edToken
	ed = nil
	limpiarFilas()
	edTitulo.Text = e.name
	edMini.Image = "rbxthumb://type=BundleThumbnail&id=" .. e.id .. "&w=150&h=150"
	edEstado.Text = "Leyendo el contenido del paquete..."
	editor.Visible = true

	local items = detallesPaquete(e.id)
	if mi ~= edToken then return end
	if #items == 0 then
		edEstado.Text = "No se pudo leer este paquete"
		return
	end
	local grupos = {}
	for _, it in ipairs(items) do
		local clave = claveDeItem(it)
		if mi ~= edToken then return end
		if clave then
			grupos[clave] = grupos[clave] or {}
			table.insert(grupos[clave], it)
		end
	end
	ed = { paquete = e, grupos = grupos, sel = {} }
	local orden = 0
	for _, r in ipairs(RANURAS) do
		if grupos[r.clave] then
			orden = orden + 1
			ed.sel[r.clave] = true
			crearFila(r, orden)
		end
	end
	if orden == 0 then
		ed = nil
		edEstado.Text = "Este paquete no tiene animaciones de movimiento"
		return
	end
	edEstado.Text = "Desmarca lo que NO quieras y toca Aplicar"
end

local function aplicarSeleccion()
	local actual = ed
	if not actual or aplicando then return end
	local alguna = false
	for _, r in ipairs(RANURAS) do
		if actual.sel[r.clave] and actual.grupos[r.clave] then alguna = true end
	end
	if not alguna then
		edEstado.Text = "Marca al menos una animación"
		return
	end
	local char = LP.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local animate = char and char:FindFirstChild("Animate")
	if not humanoid then return end
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		edEstado.Text = "Los paquetes necesitan un avatar R15"
		return
	end
	if not animate then
		edEstado.Text = "Este juego no usa el script Animate: no se puede cambiar"
		return
	end
	aplicando = true
	edEstado.Text = "Cargando animaciones..."
	local hechas, fallos = {}, {}
	for _, r in ipairs(RANURAS) do
		if actual.sel[r.clave] and actual.grupos[r.clave] then
			local anims = animsDeGrupo(actual.grupos[r.clave])
			if #anims > 0 and animate.Parent and ponerRanura(animate, r.clave, anims) then
				aplicadas[r.clave] = anims
				table.insert(hechas, r.corto)
			else
				table.insert(fallos, r.corto)
			end
		end
	end
	aplicando = false
	local texto2
	if #hechas > 0 then
		texto2 = "Aplicado: " .. table.concat(hechas, ", ")
		if #fallos > 0 then texto2 = texto2 .. " (falló: " .. table.concat(fallos, ", ") .. ")" end
		estado.Text = texto2 .. " de " .. actual.paquete.name
	else
		texto2 = "No se pudo aplicar (" .. table.concat(fallos, ", ") .. ")"
	end
	if actual == ed then edEstado.Text = texto2 end
end

local function restaurarOriginales()
	local n = 0
	for h, id in pairs(originales) do
		if h.Parent then
			h.AnimationId = id
			n = n + 1
		end
	end
	originales = setmetatable({}, { __mode = "k" })
	aplicadas = {}
	edEstado.Text = n > 0 and "Animaciones originales restauradas" or "No había nada que restaurar"
end

edCerrar.Activated:Connect(cerrarEditor)
edAplicar.Activated:Connect(function() task.spawn(aplicarSeleccion) end)
edRestaurar.Activated:Connect(restaurarOriginales)
edTodas.Activated:Connect(function()
	if not ed then return end
	local hayMarcada = false
	for clave in pairs(ed.grupos) do
		if ed.sel[clave] then hayMarcada = true end
	end
	for clave in pairs(ed.grupos) do
		ed.sel[clave] = not hayMarcada
		pintarMarca(clave)
	end
end)

---- Catálogo de paquetes
local function consultarPaquetes(palabra, orden, fueraDeVenta)
	local ok, res, pags = pcall(function()
		local p = CatalogSearchParams.new()
		p.SearchKeyword = palabra
		p.BundleTypes = { Enum.BundleType.Animations }
		pcall(function() p.SortType = Enum.CatalogSortType[orden] end)
		pcall(function() p.IncludeOffSale = fueraDeVenta end)
		pcall(function() p.Limit = 30 end)
		local c = AvatarEditorService:SearchCatalog(p)
		return convertir(c:GetCurrentPage()), c
	end)
	if ok then
		for _, e in ipairs(res) do e.paquete = true end
		return res, pags
	end
	warn("[EmoteWheel] Paquetes: " .. tostring(res))
	return {}, nil
end

local ultimaPaq = ""
local function cargarPaquetes(palabra)
	palabra = (palabra or ""):gsub("^%s+", ""):gsub("%s+$", "")
	generacion = generacion + 1
	local gen = generacion
	vista, ultimaPaq = "paquetes", palabra
	estado.Text = palabra == "" and "Cargando paquetes de animación..." or "Buscando paquetes..."
	local candidatos = palabra == "" and { "", "animation" } or variantes(palabra)
	local res, pags
	for _, w in ipairs(candidatos) do
		for _, fuera in ipairs({ false, true }) do
			local r, p = consultarPaquetes(w, palabra == "" and "MostFavorited" or "Relevance", fuera)
			if gen ~= generacion then return end
			if #r > 0 then res, pags = r, p break end
		end
		if res then break end
	end
	if not res then
		estado.Text = "No se encontraron paquetes, prueba otra palabra (ej. ninja, zombie)"
		return
	end
	lista, indice, paginas = res, 1, pags
	mostrar()
	estado.Text = palabra == "" and "Paquetes de animación (toca uno para editarlo)"
		or ("Paquetes para \"" .. palabra .. "\" (toca uno para editarlo)")
end

btnPaquetes.Activated:Connect(function()
	caja.Text = ""
	cargarPaquetes("")
end)

---------------------------------------------------------------- Eventos
local function accionBuscar()
	ultimaBusqueda = caja.Text
	if vista == "paquetes" then
		cargarPaquetes(caja.Text)
		return
	end
	vista = "busqueda"
	buscar()
end

local function verFavoritos(conservar)
	if #favoritos == 0 then
		estado.Text = "Aún no tienes favoritos, toca una estrella"
		return
	end
	generacion = generacion + 1
	vista = "favoritos"
	local copia = {}
	for _, e in ipairs(favoritos) do table.insert(copia, e) end
	local antes = conservar and indice or 1
	lista, paginas = copia, nil
	indice = math.min(antes, math.floor((#copia - 1) / 8) * 8 + 1)
	mostrar()
	estado.Text = "Favoritos (" .. #copia .. ")"
end

for i, estrella in ipairs(estrellas) do
	estrella.boton.Activated:Connect(function()
		local e = lista[espacios[i]:GetAttribute("Indice") or 0]
		if not e then return end
		local pos = posicionFavorito(e.id)
		if pos then
			table.remove(favoritos, pos)
		else
			table.insert(favoritos, { id = e.id, name = e.name })
		end
		local guardado = guardarFavoritos()
		estado.Text = (pos and "Quitado de favoritos: " or "Añadido a favoritos: ") .. e.name
		if not guardado then estado.Text = "No se pudo guardar el archivo de favoritos" end
		if vista ~= "favoritos" then
			pintarFavoritos()
		elseif #favoritos > 0 then
			verFavoritos(true)
		else
			vista = "aleatorios"
			cargarAleatorios("Ya no tienes favoritos")
		end
	end)
end

---------------------------------------------------------------- Sincronizar con otro jugador
local modo -- nil, "eligiendo" o "confirmando"
local elegido, resaltado, etiqueta

local function panel(props, padre)
	props.BackgroundColor3 = props.BackgroundColor3 or Color3.new(0, 0, 0)
	props.BackgroundTransparency = TRANS_FONDO
	local o = crear(props.Text and "TextButton" or "Frame", props, padre)
	redondear(o, UDim.new(0, 12))
	return o
end

local function texto(t, posicion, tam, padre)
	return crear("TextLabel", {
		Position = posicion, Size = tam, BackgroundTransparency = 1, Text = t,
		TextColor3 = Color3.new(1, 1, 1), TextScaled = true, Font = Enum.Font.GothamMedium,
	}, padre)
end

local aviso = panel({
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.18),
	Size = UDim2.fromOffset(340, 44), Visible = false,
}, gui)
local textoAviso = texto("", UDim2.fromScale(0.03, 0.18), UDim2.fromScale(0.94, 0.64), aviso)

local btnVolver = crear("ImageButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0, -8, 0, 0),
	Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = TRANS_FONDO,
}, aviso)
redondear(btnVolver)
crear("ImageLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.68, 0.68), BackgroundTransparency = 1,
	Image = IMG.volver, ImageTransparency = TRANS_ICONO,
}, btnVolver)

local dialogo = panel({
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(300, 120), Visible = false,
}, gui)
local pregunta = texto("", UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.38), dialogo)
local function botonDialogo(t, x, color)
	return panel({
		Text = t, Position = UDim2.fromScale(x, 0.56), Size = UDim2.fromScale(0.4, 0.34),
		BackgroundColor3 = color, TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true, Font = Enum.Font.GothamBold,
	}, dialogo)
end
local btnSi = botonDialogo("Sí", 0.07, Color3.fromRGB(0, 130, 60))
local btnNo = botonDialogo("No", 0.53, Color3.fromRGB(150, 30, 30))

local avisoNumero = 0
local function mensaje(t, segundos)
	avisoNumero = avisoNumero + 1
	local n = avisoNumero
	textoAviso.Text = t
	aviso.Visible = true
	btnVolver.Visible = segundos == nil
	if segundos then
		task.delay(segundos, function()
			if n == avisoNumero then aviso.Visible = false end
		end)
	end
end

local function quitarEsp()
	if resaltado then resaltado:Destroy() resaltado = nil end
	if etiqueta then etiqueta:Destroy() etiqueta = nil end
end

local function ponerEsp(jugador)
	quitarEsp()
	local char = jugador.Character
	resaltado = crear("Highlight", {
		Adornee = char,
		FillColor = Color3.fromRGB(0, 170, 255),
		FillTransparency = 0.55,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
	}, workspace.CurrentCamera)
	etiqueta = crear("BillboardGui", {
		Adornee = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"),
		Size = UDim2.fromOffset(220, 40),
		StudsOffset = Vector3.new(0, 2.5, 0),
		AlwaysOnTop = true,
	}, workspace.CurrentCamera)
	local t = texto(jugador.DisplayName .. " (@" .. jugador.Name .. ")", UDim2.new(), UDim2.fromScale(1, 0.6), etiqueta)
	t.TextStrokeTransparency = 0.2
end

local function elegir()
	modo, elegido = "eligiendo", nil
	quitarEsp()
	abrir(false)
	dialogo.Visible = false
	mensaje("Toca a un jugador para sincronizar su emote")
end

cancelarSeleccion = function()
	if not modo then return false end
	modo, elegido = nil, nil
	quitarEsp()
	aviso.Visible, dialogo.Visible = false, false
	return true
end

local function jugadorEnPunto(punto)
	local camara = workspace.CurrentCamera
	local rayo = camara:ScreenPointToRay(punto.X, punto.Y)
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = { LP.Character }
	local golpe = workspace:Raycast(rayo.Origin, rayo.Direction * 1000, filtro)
	local modelo = golpe and golpe.Instance:FindFirstAncestorOfClass("Model")
	while modelo do
		local j = Players:GetPlayerFromCharacter(modelo)
		if j and j ~= LP then return j end
		modelo = modelo:FindFirstAncestorOfClass("Model")
	end
	-- Si el toque pasó muy cerca de alguien, también cuenta
	local mejor, distancia = nil, 60
	for _, j in ipairs(Players:GetPlayers()) do
		local raiz = j ~= LP and j.Character and j.Character:FindFirstChild("HumanoidRootPart")
		if raiz then
			local p, visible = camara:WorldToScreenPoint(raiz.Position)
			local d = (Vector2.new(p.X, p.Y) - Vector2.new(punto.X, punto.Y)).Magnitude
			if visible and d < distancia then mejor, distancia = j, d end
		end
	end
	return mejor
end

-- Animaciones de movimiento que no son emotes
local MOVIMIENTO = { "idle", "walk", "run", "jump", "fall", "climb", "swim", "swimidle",
	"sit", "toolnone", "toollunge", "toolslash", "pose", "mood" }

local function pistaEmote(char)
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then return nil end
	local ignorar = {}
	local animate = char:FindFirstChild("Animate")
	if animate then
		for _, nombre in ipairs(MOVIMIENTO) do
			local grupo = animate:FindFirstChild(nombre)
			if grupo then
				for _, a in ipairs(grupo:GetDescendants()) do
					if a:IsA("Animation") then ignorar[a.AnimationId] = true end
				end
			end
		end
	end
	local mejor, rango = nil, -2
	for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
		if t.Animation and not ignorar[t.Animation.AnimationId] then
			local r = t.Priority == Enum.AnimationPriority.Core and -1 or t.Priority.Value
			if r > rango then mejor, rango = t, r end
		end
	end
	return mejor
end

local function sincronizar(jugador)
	local char = LP.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	local otro = jugador.Character and jugador.Character:FindFirstChildOfClass("Humanoid")
	if not (animator and otro) then return mensaje("No se pudo sincronizar", 3) end
	if otro.RigType ~= humanoid.RigType then
		return mensaje("No se puede: usan avatares distintos (R6 / R15)", 4)
	end
	detener()
	local turno = sincToken
	vigilar(humanoid)
	mensaje("Sincronizando con @" .. jugador.Name .. " (camina o salta para parar)", 4)
	task.spawn(function()
		local actual
		while turno == sincToken and jugador.Parent do
			local suya = pistaEmote(jugador.Character)
			local ok, err = pcall(function()
				if not suya then
					if pista then pista:Stop(0.15) pista, actual = nil, nil end
					return
				end
				local id = suya.Animation.AnimationId
				if id ~= actual then
					if pista then pista:Stop(0.1) end
					local anim = Instance.new("Animation")
					anim.AnimationId = id
					pista = animator:LoadAnimation(anim)
					pista.Priority = Enum.AnimationPriority.Action4
					pista.Looped = suya.Looped
					pista:Play(0.1)
					actual = id
				end
				pista:AdjustSpeed(suya.Speed)
				if pista.IsPlaying and math.abs(pista.TimePosition - suya.TimePosition) > 0.25 then
					pista.TimePosition = suya.TimePosition
				end
			end)
			if not ok then warn("[EmoteWheel] Sincronizar: " .. tostring(err)) end
			task.wait(0.2)
		end
		if turno == sincToken then detener() end -- el otro jugador salió
	end)
end

btnSinc.Activated:Connect(elegir)
btnVolver.Activated:Connect(function()
	cancelarSeleccion()
	abrir(true)
end)
btnSi.Activated:Connect(function()
	local jugador = elegido
	if not jugador then return end
	modo, elegido = nil, nil
	dialogo.Visible = false
	sincronizar(jugador)
	local marca = resaltado
	task.delay(3, function()
		if resaltado == marca then quitarEsp() end
	end)
end)
btnNo.Activated:Connect(elegir)

local toques = {}
local alTocar = UserInputService.InputBegan:Connect(function(input, procesado)
	local t = input.UserInputType
	if modo == "eligiendo" and not procesado
		and (t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1) then
		toques[input] = Vector2.new(input.Position.X, input.Position.Y)
	end
end)
local alLevantar = UserInputService.InputEnded:Connect(function(input)
	local inicio = toques[input]
	toques[input] = nil
	if not inicio or modo ~= "eligiendo" then return end
	local fin = Vector2.new(input.Position.X, input.Position.Y)
	if (fin - inicio).Magnitude > 15 then return end -- estaba moviendo la cámara
	local jugador = jugadorEnPunto(fin)
	if not jugador or not jugador.Character then return end
	modo, elegido = "confirmando", jugador
	ponerEsp(jugador)
	pregunta.Text = "¿Sincronizar con @" .. jugador.Name .. "?"
	dialogo.Visible = true
end)

-- El botón de actualizar recarga los resultados de la vista actual
local function actualizar()
	if vista == "favoritos" then
		leerFavoritos()
		if #favoritos > 0 then verFavoritos(false) else vista = "aleatorios" cargarAleatorios() end
	elseif vista == "paquetes" then
		cargarPaquetes(ultimaPaq)
	elseif vista == "mios" then
		misEmotes()
	elseif vista == "busqueda" then
		caja.Text = ultimaBusqueda
		buscar()
		local gen = generacion
		if #lista > 8 and gen == generacion then
			mezclar(lista)
			indice = 1
			mostrar()
		end
	else
		cargarAleatorios()
	end
end

btnGlobal.Activated:Connect(function()
	vista = "aleatorios"
	caja.Text = ""
	cargarAleatorios("Catálogo global")
end)
btnFavoritos.Activated:Connect(function() verFavoritos(false) end)
btnSiguiente.Activated:Connect(siguiente)
btnAnterior.Activated:Connect(anterior)
btnBuscar.Activated:Connect(accionBuscar)
caja.FocusLost:Connect(function(enter) if enter then accionBuscar() end end)
btnActualizar.Activated:Connect(actualizar)
btnMochila.Activated:Connect(function()
	vista = "mios"
	misEmotes()
end)

local alReaparecer = LP.CharacterAdded:Connect(detener)

entorno.EmoteWheelCerrar = function()
	detener()
	alReaparecer:Disconnect()
	alMover:Disconnect()
	alTocar:Disconnect()
	alLevantar:Disconnect()
	quitarEsp()
	alSoltar:Disconnect()
	alReaparecerPaq:Disconnect()
	gui:Destroy()
end

-- Comprueba de verdad si Roblox puede mostrar una imagen
local function seMuestra(imagen, segundos)
	local prueba = crear("ImageLabel", {
		Size = UDim2.fromOffset(2, 2),
		BackgroundTransparency = 1,
		ImageTransparency = 0.99,
		Image = imagen,
	}, gui)
	local limite = os.clock() + segundos
	while prueba.Parent and not prueba.IsLoaded and os.clock() < limite do task.wait(0.2) end
	local cargo = prueba.IsLoaded
	prueba:Destroy()
	return cargo
end

local function reemplazar(vieja, nueva)
	for _, obj in ipairs(gui:GetDescendants()) do
		if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and obj.Image == vieja then
			obj.Image = nueva
		end
	end
end

-- Primero GitHub; si no carga se queda el ID de Roblox
for nombre, archivo in pairs(ARCHIVOS) do
	task.spawn(function()
		local actual = IMG[nombre]
		local github = cargarImagen(archivo)
		if not gui.Parent then return end
		if github and seMuestra(github, 6) then
			IMG[nombre] = github
			reemplazar(actual, github)
			pintarFavoritos()
		elseif gui.Parent and not seMuestra(actual, 6) and gui.Parent then
			-- por si el ID es de un Decal y no de la textura
			IMG[nombre] = "rbxthumb://type=Asset&id=" .. IDS[nombre] .. "&w=420&h=420"
			reemplazar(actual, IMG[nombre])
			pintarFavoritos()
		end
	end)
end

task.spawn(cargarAleatorios)

]====],
}

POSTS[#POSTS + 1] = {
	Title = "Game Tools v1.0", File = "GameTools.lua", Icon = "🛠️", Tag = "Herramientas",
	Description = "Paleta de comandos, ajustes, perfiles y atajos, con comandos de movimiento y personaje.",
	Code = [====[
-- GAME TOOLS v1.0 — SCRIPT ÚNICO (Bloque 1 núcleo + Bloque 2 movimiento/personaje)
-- Pega TODO este archivo en Delta/Solara y ejecútalo una sola vez.
-- Para añadir más bloques: pégalos dentro de un nuevo «do ... end» justo antes del último «return GT».

--[[
════════════════════════════════════════════════════════════════
  GAME TOOLS v1.0  —  BLOQUE 1: NÚCLEO
  Local (solo afecta a tu cliente) · Delta / Solara · móvil + PC
  Contenido de este bloque:
    1. Servicios y utilidades
    2. Temas y notificaciones
    3. Gestor de reversión (Rev)
    4. Registro de comandos, parser, alias, cadenas, sugerencias
    5. Interfaz glass (ventana, burbuja, sidebar, páginas)
    6. Paleta · Cambios · Ajustes · Perfiles · Atajos
    7. Chat con ";" (TextChatService + Chatted)
    8. Spec (panel de 4 botones)
    9. Comandos de ejemplo: speed, jump, fov, fullbright
  Los siguientes bloques solo usan GT:AddCommand / AddToggle / AddSlider.
  Atajos por defecto: RightShift = abrir/cerrar · Delete = pánico
════════════════════════════════════════════════════════════════
]]

-- ═══ 1. SERVICIOS Y UTILIDADES ═══════════════════════════════
local env = (getgenv and getgenv()) or _G
if env.GameTools and env.GameTools.Destroy then pcall(function() env.GameTools:Destroy() end) end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UIS              = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Lighting         = game:GetService("Lighting")
local HttpService      = game:GetService("HttpService")
local TextChatService  = game:GetService("TextChatService")
local Workspace        = game:GetService("Workspace")
local LP               = Players.LocalPlayer

local GT = {
	Version = "1.0.0",
	UpdateURL = "",            -- ← pon aquí tu URL raw de GitHub para GT:Update()
	Commands = {}, Alias = {}, Order = {},
	UserAlias = { s = "speed", j = "jump", vf = "vehiclefly" },
	Active = {}, UndoStack = {}, History = {},
	Pages = {}, _tabs = {}, _rows = {}, _groups = {}, _themed = {}, _conns = {},
	Binds = { Toggle = Enum.KeyCode.RightShift, Panic = Enum.KeyCode.Delete },
	CustomBinds = {},          -- [KeyCode] = "línea de comando"
	Settings = { Theme = "Oscuro", Accent = Color3.fromRGB(110, 140, 255), EspColors = {} },
}
env.GameTools = GT

local function cam() return Workspace.CurrentCamera end
local function trim(s) return (tostring(s):gsub("^%s+", ""):gsub("%s+$", "")) end
local function conn(signal, fn) local c = signal:Connect(fn); table.insert(GT._conns, c); return c end
local function getHum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = LP.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
GT.Util = { cam = cam, trim = trim, conn = conn, getHum = getHum, getRoot = getRoot }

local function lev(a, b) -- distancia de edición para "¿Quisiste decir…?"
	local la, lb = #a, #b
	if la == 0 then return lb end
	if lb == 0 then return la end
	local prev = {}
	for j = 0, lb do prev[j] = j end
	for i = 1, la do
		local cur = { [0] = i }
		for j = 1, lb do
			local cost = (a:byte(i) == b:byte(j)) and 0 or 1
			cur[j] = math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost)
		end
		prev = cur
	end
	return prev[lb]
end

-- ═══ 2. TEMAS, CONSTRUCTOR DE UI Y NOTIFICACIONES ═══════════
local Themes = {
	Oscuro = { bg = Color3.fromRGB(18, 20, 28), panel = Color3.fromRGB(30, 33, 46), text = Color3.fromRGB(235, 238, 250),
		sub = Color3.fromRGB(150, 157, 180), stroke = Color3.fromRGB(255, 255, 255),
		gradA = Color3.fromRGB(36, 40, 62), gradB = Color3.fromRGB(14, 15, 22) },
	Claro = { bg = Color3.fromRGB(240, 243, 250), panel = Color3.fromRGB(255, 255, 255), text = Color3.fromRGB(28, 32, 48),
		sub = Color3.fromRGB(95, 102, 125), stroke = Color3.fromRGB(0, 0, 0),
		gradA = Color3.fromRGB(255, 255, 255), gradB = Color3.fromRGB(220, 227, 242) },
}
local function T(key) if key == "accent" then return GT.Settings.Accent end return Themes[GT.Settings.Theme][key] end
local function themed(inst, prop, key) inst[prop] = T(key); table.insert(GT._themed, { inst, prop, key }); return inst end

local function New(class, props, kids)
	local i = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do if k == "Parent" then parent = v else i[k] = v end end
	for _, k in ipairs(kids or {}) do k.Parent = i end
	i.Parent = parent
	return i
end
local function corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function mkStroke(tr) local s = New("UIStroke", { Thickness = 1, Transparency = tr or 0.85, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }); themed(s, "Color", "stroke"); return s end
local function tw(inst, t, props, style, dir)
	local tween = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tween:Play(); return tween
end
local function label(props, colorKey)
	props.BackgroundTransparency = 1; props.Font = props.Font or Enum.Font.Gotham; props.TextSize = props.TextSize or 13
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	local l = New("TextLabel", props); themed(l, "TextColor3", colorKey or "text"); return l
end

local function guiParent()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and h then return h end
	return game:GetService("CoreGui")
end
local Gui = New("ScreenGui", { Name = "GT_" .. HttpService:GenerateGUID(false):sub(1, 6), ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, IgnoreGuiInset = true })
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
Gui.Parent = guiParent()

-- Notificaciones apiladas (esquina superior derecha, con resorte)
local NotifHolder = New("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.new(0, 270, 1, -20),
	BackgroundTransparency = 1, ZIndex = 50, Parent = Gui }, { New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
local notifN = 0
function GT:Notify(text, kind, dur)
	dur = dur or 3
	local col = (kind == "error" and Color3.fromRGB(255, 95, 110)) or (kind == "warn" and Color3.fromRGB(255, 190, 80))
		or (kind == "ok" and Color3.fromRGB(90, 220, 150)) or T("accent")
	notifN = notifN + 1
	local wrap = New("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = notifN, Parent = NotifHolder })
	local card = New("Frame", { Position = UDim2.new(1.2, 0, 0, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.1, Parent = wrap }, { corner(10), mkStroke(0.7) })
	themed(card, "BackgroundColor3", "bg")
	New("Frame", { Size = UDim2.new(0, 4, 1, -12), Position = UDim2.new(0, 6, 0, 6), BackgroundColor3 = col, Parent = card }, { corner(2) })
	label({ Text = tostring(text), TextWrapped = true, TextSize = 12, Position = UDim2.new(0, 18, 0, 0), Size = UDim2.new(1, -24, 1, 0), Parent = card })
	tw(card, 0.45, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back)
	local kids = {}
	for _, c in ipairs(NotifHolder:GetChildren()) do if c:IsA("Frame") then table.insert(kids, c) end end
	if #kids > 5 then kids[1]:Destroy() end
	task.delay(dur, function()
		if wrap.Parent then
			tw(card, 0.3, { Position = UDim2.new(1.2, 0, 0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Wait()
			wrap:Destroy()
		end
	end)
end

-- ═══ 3. GESTOR DE REVERSIÓN ══════════════════════════════════
-- Cada comando recibe un "store" propio donde guarda ORIGINALES antes de cambiar nada.
local Rev = { Hidden = New("Folder", { Name = "GT_Hidden", Parent = Gui }) }
GT.Rev = Rev
function Rev.Save(store, key, value) -- guarda solo la primera vez (el valor original real)
	store.orig = store.orig or {}; store.has = store.has or {}
	if not store.has[key] then store.has[key] = true; store.orig[key] = value end
end
function Rev.Get(store, key) return store.orig and store.orig[key] end
function Rev.Conn(store, signal, fn) -- conexión que se corta sola al revertir
	store.conns = store.conns or {}; local c = signal:Connect(fn); table.insert(store.conns, c); return c
end
function Rev.ClearConns(store)
	for _, c in ipairs(store.conns or {}) do pcall(function() c:Disconnect() end) end
	store.conns = {}
end
function Rev.Hide(store, inst) -- "eliminar" = mover a carpeta oculta, nunca Destroy
	store.hidden = store.hidden or {}
	table.insert(store.hidden, { inst = inst, parent = inst.Parent })
	inst.Parent = Rev.Hidden
end
function Rev.RestoreHidden(store)
	for _, h in ipairs(store.hidden or {}) do
		if h.inst and h.parent and h.parent.Parent then pcall(function() h.inst.Parent = h.parent end) end
	end
	store.hidden = nil
end

function GT:PushAction(label_, undoFn) table.insert(self.UndoStack, { type = "action", name = label_, undo = undoFn }) end

function GT:Off(name, silent)
	local act, cmd = self.Active[name], self.Commands[name]
	if not act then if not silent then self:Notify("«" .. name .. "» no estaba activo", "warn") end return false end
	Rev.ClearConns(act.store)
	if cmd and cmd.revert then local ok, e = pcall(cmd.revert, act.store, self); if not ok then warn("[GT] revert " .. name .. ": " .. tostring(e)) end end
	Rev.RestoreHidden(act.store)
	self.Active[name] = nil
	if not silent then self:Notify(name .. " desactivado y restaurado", "ok", 2) end
	self:_Refresh(); return true
end

function GT:ResetAll()
	local names = {}
	for n in pairs(self.Active) do table.insert(names, n) end
	for _, n in ipairs(names) do self:Off(n, true) end
	self.UndoStack = {}
	self:_Refresh(); self:Notify("Todo restaurado (" .. #names .. " cambios revertidos)", "ok")
end

function GT:Undo(onlyActions)
	for i = #self.UndoStack, 1, -1 do
		local e = self.UndoStack[i]
		if e.type == "action" then
			table.remove(self.UndoStack, i)
			pcall(e.undo); self:Notify("Revertido: " .. e.name, "ok", 2)
			return true
		elseif not onlyActions then
			table.remove(self.UndoStack, i)
			if self.Active[e.name] then self:Off(e.name); return true end
		end
	end
	self:Notify("No hay nada que deshacer", "warn", 2); return false
end

-- ═══ 4. REGISTRO DE COMANDOS Y PARSER ════════════════════════
-- kind: "toggle" (on/off) · "value" (número con rango) · "text" (argumento texto, reversible) · "action" (puntual)
local function rangeText(c)
	if c.kind == "value" or (c.kind == "action" and (c.min or c.max)) then return ("rango %s–%s · def %s"):format(tostring(c.min), tostring(c.max), tostring(c.default))
	elseif c.kind == "toggle" then return "on/off"
	elseif c.kind == "text" then return "texto: " .. (c.usage or "<arg>")
	else return "acción" .. (c.args and (" " .. (c.usage or "<arg>")) or "") end
end

function GT:AddCommand(name, def)
	name = name:lower(); def = def or {}
	def.name = name; def.section = def.section or "General"
	if not def.kind then
		if def.min or def.max then def.kind = "value" elseif def.revert then def.kind = "toggle" else def.kind = "action" end
	end
	if (def.kind == "value" or (def.kind == "action" and (def.min or def.max))) and def.default == nil then def.default = def.min or 0 end
	def.apply = def.apply or function() end
	self.Commands[name] = def
	for _, a in ipairs(def.aliases or {}) do self.Alias[a:lower()] = name end
	table.insert(self.Order, name)
	if self._uiReady then self:_AddRow(def); self:_RefreshHelp() end
	return def
end
function GT:AddToggle(name, def) def = def or {}; def.kind = "toggle"; return self:AddCommand(name, def) end
function GT:AddSlider(name, def) def = def or {}; def.kind = "value"; def.slider = true; return self:AddCommand(name, def) end

function GT:Resolve(word)
	word = word:lower()
	word = self.UserAlias[word] or word
	if self.Commands[word] then return self.Commands[word], false end
	if self.Alias[word] then return self.Commands[self.Alias[word]], false end
	if #word > 2 and word:sub(1, 2) == "un" then
		local base = word:sub(3); base = self.UserAlias[base] or base
		local c = self.Commands[base] or self.Commands[self.Alias[base] or ""]
		if c then return c, true end
	end
end
function GT:Suggest(word)
	word = word:lower(); local best, bd = nil, math.max(2, math.floor(#word / 3))
	local function try(n) local d = lev(word, n); if d <= bd then best, bd = n, d end end
	for n in pairs(self.Commands) do try(n) end
	for a, n in pairs(self.Alias) do if lev(word, a) < bd then best, bd = n, lev(word, a) end end
	return best
end

function GT:Apply(cmd, value)
	local act = self.Active[cmd.name]
	local first = (act == nil)
	if cmd.kind ~= "action" and first then act = { store = {}, value = value }; self.Active[cmd.name] = act end
	local store = act and act.store or {}
	if act then act.value = value end
	local ok, ret = pcall(cmd.apply, value, store, self)
	if not ok then
		if cmd.kind ~= "action" and first then Rev.ClearConns(store); self.Active[cmd.name] = nil end
		self:Notify(cmd.name .. ": error → " .. tostring(ret), "error", 4); return false
	end
	if cmd.kind == "action" then
		if type(ret) == "function" then self:PushAction(cmd.name, ret) end
	elseif first then table.insert(self.UndoStack, { type = "on", name = cmd.name }) end
	self:_Refresh(); return true
end

function GT:RunOne(text, source)
	text = trim(text); if text == "" then return false end
	local tokens = {}
	for w in text:gmatch("%S+") do tokens[#tokens + 1] = w end
	local word = table.remove(tokens, 1)
	local cmd, isUn = self:Resolve(word)
	if not cmd then
		local s = self:Suggest(word)
		self:Notify(s and ('Comando desconocido. ¿Quisiste decir "' .. s .. '"?') or ("Comando desconocido: " .. word), "warn", 4)
		return false
	end
	local off = isUn
	if #tokens > 0 and tokens[#tokens]:lower() == "off" then off = true; table.remove(tokens) end
	if off then
		if cmd.kind == "action" then self:Notify("«" .. cmd.name .. "» es puntual: usa ;back o ;undo", "warn"); return false end
		return self:Off(cmd.name)
	end
	if cmd.kind == "value" or (cmd.kind == "action" and (cmd.min or cmd.max)) then
		local v = tonumber(tokens[1])
		if v == nil then
			if tokens[1] then self:Notify("Valor inválido «" .. tokens[1] .. "», uso el de por defecto (" .. tostring(cmd.default) .. ")", "warn") end
			v = cmd.default
		end
		if cmd.min and v < cmd.min then self:Notify(cmd.name .. ": mínimo " .. cmd.min .. " (valor limitado)", "warn"); v = cmd.min
		elseif cmd.max and v > cmd.max then self:Notify(cmd.name .. ": máximo " .. cmd.max .. " (valor limitado)", "warn"); v = cmd.max end
		return self:Apply(cmd, v)
	elseif cmd.kind == "toggle" then
		if self.Active[cmd.name] and #tokens == 0 then return self:Off(cmd.name) end
		return self:Apply(cmd, true)
	else -- text / action
		return self:Apply(cmd, table.concat(tokens, " "))
	end
end

function GT:Run(line, source)
	line = trim(line); if line == "" then return end
	if source ~= "repeat" then
		table.insert(self.History, line); if #self.History > 50 then table.remove(self.History, 1) end
		self._lastLine = line; self:_RefreshHistory()
	end
	local pos = 1
	while true do -- cadenas: "Fly 80 + Esp 300" (el "+" debe ir entre espacios)
		local a, b = line:find(" + ", pos, true)
		if not a then self:RunOne(line:sub(pos), source); break end
		self:RunOne(line:sub(pos, a - 1), source); pos = b + 1
	end
end

-- Al reaparecer se reaplican los cambios activos ligados al personaje
conn(LP.CharacterAdded, function()
	task.wait(0.7)
	for name, act in pairs(GT.Active) do
		local c = GT.Commands[name]
		if c and c.scope == "char" then
			Rev.ClearConns(act.store); act.store = {}
			pcall(c.apply, act.value, act.store, GT)
		end
	end
end)

-- ═══ 5. VENTANA GLASS ════════════════════════════════════════
local function autoScale()
	local vp = (cam() and cam().ViewportSize) or Vector2.new(1280, 720)
	return math.clamp(math.min(vp.X / 620, vp.Y / 400, 1), 0.55, 1.15)
end
local function makeDraggable(handle, target, scaleInst)
	local st = { moved = false }; local dragging, start, startPos
	handle.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging, st.moved, start, startPos = true, false, i.Position, target.Position
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	conn(UIS.InputChanged, function(i)
		if dragging and isMove(i) then
			local k = scaleInst and scaleInst.Scale or 1
			local d = (i.Position - start) / k
			if d.Magnitude > 6 then st.moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X * k, startPos.Y.Scale, startPos.Y.Offset + d.Y * k)
		end
	end)
	return st
end
GT.Util.makeDraggable, GT.Util.New, GT.Util.tw, GT.Util.T, GT.Util.themed, GT.Util.label, GT.Util.corner =
	makeDraggable, New, tw, T, themed, label, corner

local WIN_W, WIN_H = 580, 380
local Root = New("Frame", { Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, WIN_W, 0, WIN_H), BackgroundTransparency = 1, Parent = Gui })
local RootScale = New("UIScale", { Scale = autoScale(), Parent = Root })
for i, off in ipairs({ 6, 16, 28 }) do -- sombras por capas
	New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, i * 3), Size = UDim2.new(1, off, 1, off),
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.7 + i * 0.08, ZIndex = 0, Parent = Root }, { corner(14 + i * 4) })
end
local Main = New("Frame", { Name = "Main", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.1, ClipsDescendants = true, ZIndex = 1, Parent = Root },
	{ corner(14), mkStroke(0.8) })
themed(Main, "BackgroundColor3", "bg")
local Grad = New("UIGradient", { Rotation = 60, Transparency = NumberSequence.new(0.35), Parent = Main })

local Top = New("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Parent = Main })
label({ Text = "⚡  Game Tools", Font = Enum.Font.GothamBold, TextSize = 15, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(0.5, 0, 1, 0), Parent = Top })
label({ Text = "v" .. GT.Version, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -120, 0, 0), Size = UDim2.new(0, 50, 1, 0), Parent = Top }, "sub")
local function topBtn(txt, xOff)
	local b = New("TextButton", { Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, BackgroundTransparency = 0.6,
		Size = UDim2.new(0, 28, 0, 24), Position = UDim2.new(1, xOff, 0, 7), Parent = Top }, { corner(7) })
	themed(b, "BackgroundColor3", "panel"); themed(b, "TextColor3", "text"); return b
end
local BtnMin, BtnClose = topBtn("–", -70), topBtn("✕", -36)
makeDraggable(Top, Root, RootScale)

local Sidebar = New("ScrollingFrame", { Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(0, 150, 1, -38), BackgroundTransparency = 1,
	ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0, Parent = Main },
	{ New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }), New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 4) }) })
local Content = New("Frame", { Position = UDim2.new(0, 154, 0, 38), Size = UDim2.new(1, -154, 1, -38), BackgroundTransparency = 1, ClipsDescendants = true, Parent = Main })
local Divider = New("Frame", { Position = UDim2.new(0, 152, 0, 44), Size = UDim2.new(0, 1, 1, -56), BackgroundTransparency = 0.88, BorderSizePixel = 0, Parent = Main })
themed(Divider, "BackgroundColor3", "stroke")

-- Esquina para redimensionar
local Grip = New("TextButton", { Text = "◢", TextSize = 14, BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.new(0, 22, 0, 22),
	Position = UDim2.new(1, -22, 1, -22), ZIndex = 5, Parent = Main })
themed(Grip, "TextColor3", "sub")
do
	local rs, s0, z0
	Grip.InputBegan:Connect(function(i)
		if isPress(i) then rs, s0, z0 = i.Position, Root.Size, RootScale.Scale
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then rs = nil end end) end
	end)
	conn(UIS.InputChanged, function(i)
		if rs and isMove(i) then
			local d = (i.Position - rs) / z0
			Root.Size = UDim2.new(0, math.clamp(s0.X.Offset + d.X, 400, 900), 0, math.clamp(s0.Y.Offset + d.Y, 270, 620))
		end
	end)
end

-- Burbuja (ventana minimizada)
local Bubble = New("TextButton", { Text = "⚡", TextSize = 22, Font = Enum.Font.GothamBold, AutoButtonColor = false, Visible = false,
	Size = UDim2.new(0, 48, 0, 48), Position = UDim2.new(0, 20, 0.5, 0), BackgroundTransparency = 0.1, Parent = Gui }, { corner(24), mkStroke(0.6) })
themed(Bubble, "BackgroundColor3", "accent"); themed(Bubble, "TextColor3", "text")
local bubbleDrag = makeDraggable(Bubble, Bubble, nil)

-- Blur de fondo
local Blur = New("BlurEffect", { Size = 0, Parent = Lighting })

function GT:OpenWindow()
	self._open = true; Bubble.Visible = false
	RootScale.Scale = autoScale() * 0.8; Root.Visible = true
	tw(RootScale, 0.5, { Scale = autoScale() }, Enum.EasingStyle.Back)
	tw(Blur, 0.4, { Size = 14 })
end
function GT:CloseWindow(toBubble)
	self._open = false
	tw(Blur, 0.3, { Size = 0 })
	tw(RootScale, 0.3, { Scale = autoScale() * 0.8 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Connect(function()
		if not self._open then Root.Visible = false; Bubble.Visible = toBubble and true or false end
	end)
end
function GT:ToggleWindow() if self._open then self:CloseWindow(false) else self:OpenWindow() end end
BtnMin.Activated:Connect(function() GT:CloseWindow(true) end)
Bubble.Activated:Connect(function() if not bubbleDrag.moved then GT:OpenWindow() end end)
BtnClose.Activated:Connect(function() GT:Destroy() end)   -- cerrar menú = restaurar todo
conn(cam():GetPropertyChangedSignal("ViewportSize"), function() if GT._open then RootScale.Scale = autoScale() end end)

-- ═══ Sidebar: grupos colapsables y páginas ═══
local GroupOrder = { Principal = 1, Comandos = 2, Sistema = 3 }
local SectionIcons = { Movimiento = "🏃", ["Cámara"] = "🎥", Visuales = "👁", Servidor = "🌐", Desarrollo = "🛠", Rendimiento = "📈",
	Sistema = "⚙", Personaje = "🧍", Audio = "🔊", Chat = "💬", Mundo = "🗺", General = "★" }

function GT:_Group(title)
	if self._groups[title] then return self._groups[title] end
	local ord = (GroupOrder[title] or 2) * 100
	local header = New("TextButton", { Text = "▾  " .. title:upper(), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = ord, Parent = Sidebar })
	themed(header, "TextColor3", "sub")
	local box = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = ord + 1, Parent = Sidebar },
		{ New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }) })
	header.Activated:Connect(function() box.Visible = not box.Visible; header.Text = (box.Visible and "▾  " or "▸  ") .. title:upper() end)
	self._groups[title] = box; return box
end

function GT:AddPage(group, name, icon)
	if self.Pages[name] then return self.Pages[name] end
	local box = self:_Group(group)
	local btn = New("TextButton", { Text = "  " .. (icon or "•") .. "  " .. name, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Parent = box }, { corner(8) })
	themed(btn, "TextColor3", "text"); themed(btn, "BackgroundColor3", "accent")
	local page = New("ScrollingFrame", { Visible = false, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ScrollBarThickness = 3, BorderSizePixel = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = Content },
		{ New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		  New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 24) }) })
	self.Pages[name] = page; self._tabs[name] = btn
	btn.Activated:Connect(function() self:ShowPage(name) end)
	return page
end

function GT:ShowPage(name)
	local page = self.Pages[name]; if not page then return end
	for n, p in pairs(self.Pages) do
		p.Visible = (n == name)
		tw(self._tabs[n], 0.25, { BackgroundTransparency = (n == name) and 0.75 or 1 })
	end
	page.Position = UDim2.new(0, 22, 0, 0)
	tw(page, 0.4, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back) -- resorte al cambiar de sección
	self.CurrentPage = name
end

function GT:_EnsureSection(sec)
	return self.Pages[sec] or self:AddPage("Comandos", sec, SectionIcons[sec] or "•")
end

-- Fila automática de un comando (toggle / slider / texto / acción)
function GT:_AddRow(cmd)
	local page = self:_EnsureSection(cmd.section)
	local slider = cmd.kind == "value" and cmd.min and cmd.max
	local row = New("Frame", { Size = UDim2.new(1, 0, 0, slider and 66 or 46), BackgroundTransparency = 0.55, LayoutOrder = #self.Order, Parent = page }, { corner(9), mkStroke(0.9) })
	themed(row, "BackgroundColor3", "panel")
	label({ Text = cmd.name, Font = Enum.Font.GothamBold, TextSize = 14, Position = UDim2.new(0, 10, 0, 5), Size = UDim2.new(1, -150, 0, 18), Parent = row })
	label({ Text = (cmd.desc and (cmd.desc .. " · ") or "") .. rangeText(cmd), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, 10, 0, 23), Size = UDim2.new(1, -150, 0, 14), Parent = row }, "sub")
	local hasBox = cmd.kind == "value" or cmd.kind == "text" or cmd.args
	local box
	if hasBox then
		box = New("TextBox", { Text = cmd.kind == "value" and tostring(cmd.default) or "", PlaceholderText = cmd.usage or "", ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 12,
			Size = UDim2.new(0, 64, 0, 26), Position = UDim2.new(1, -140, 0, 10), BackgroundTransparency = 0.4, Parent = row }, { corner(7) })
		themed(box, "BackgroundColor3", "bg"); themed(box, "TextColor3", "text")
	end
	local btn = New("TextButton", { Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, Size = UDim2.new(0, 60, 0, 26),
		Position = UDim2.new(1, -70, 0, 10), Parent = row }, { corner(7) })
	themed(btn, "TextColor3", "text")
	self._rows[cmd.name] = function()
		if cmd.kind == "action" then btn.Text = "Ejecutar"; btn.BackgroundColor3 = T("accent"); btn.BackgroundTransparency = 0.3; return end
		local on = self.Active[cmd.name] ~= nil
		btn.Text = on and "ON" or "OFF"; btn.BackgroundColor3 = on and T("accent") or T("bg"); btn.BackgroundTransparency = on and 0.1 or 0.4
	end
	self._rows[cmd.name]()
	btn.Activated:Connect(function()
		local arg = box and box.Text or ""
		if cmd.kind == "toggle" then self:Run(cmd.name, "ui")
		elseif cmd.kind == "action" then self:Run(cmd.name .. " " .. arg, "ui")
		elseif self.Active[cmd.name] then self:Off(cmd.name) else self:Run(cmd.name .. " " .. arg, "ui") end
	end)
	if box then box.FocusLost:Connect(function(enter) if enter and (self.Active[cmd.name] or cmd.kind == "action") then self:Run(cmd.name .. " " .. box.Text, "ui") end end) end
	if slider then -- slider táctil: aplica al soltar
		local hit = New("Frame", { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 1, -26), BackgroundTransparency = 1, Parent = row })
		local bar = New("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), BackgroundTransparency = 0.5, Parent = hit }, { corner(3) })
		themed(bar, "BackgroundColor3", "bg")
		local def = (cmd.default - cmd.min) / math.max(cmd.max - cmd.min, 1e-9)
		local fill = New("Frame", { Size = UDim2.new(def, 0, 1, 0), BorderSizePixel = 0, Parent = bar }, { corner(3) }); themed(fill, "BackgroundColor3", "accent")
		local dragging = false
		local function setX(x)
			local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
			local v = cmd.min + (cmd.max - cmd.min) * rel
			v = ((cmd.max - cmd.min) >= 20) and math.floor(v + 0.5) or math.floor(v * 10 + 0.5) / 10
			fill.Size = UDim2.new(rel, 0, 1, 0); if box then box.Text = tostring(v) end
		end
		hit.InputBegan:Connect(function(i) if isPress(i) then dragging = true; setX(i.Position.X) end end)
		conn(UIS.InputChanged, function(i) if dragging and isMove(i) then setX(i.Position.X) end end)
		conn(UIS.InputEnded, function(i) if dragging and isPress(i) then dragging = false; self:Run(cmd.name .. " " .. (box and box.Text or ""), "ui") end end)
	end
end

-- ═══ 6. PÁGINAS: PALETA · CAMBIOS · AJUSTES ══════════════════
local function button(text, parent, order)
	local b = New("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, BackgroundTransparency = 0.25,
		Size = UDim2.new(0, 110, 0, 28), LayoutOrder = order or 0, Parent = parent }, { corner(8) })
	themed(b, "BackgroundColor3", "accent"); themed(b, "TextColor3", "text"); return b
end

local PagePalette  = GT:AddPage("Principal", "Paleta", "🔎")
local PageChanges  = GT:AddPage("Principal", "Cambios", "↩")
local PageHelp     = GT:AddPage("Principal", "Ayuda", "❓")
local PageSettings = GT:AddPage("Sistema", "Ajustes", "⚙")

-- ── Paleta: buscador global con autocompletado ──
label({ Text = "Los mensajes con «;» en el chat pueden verlos otros jugadores. Esta paleta es la opción discreta: escribe sin «;».",
	TextWrapped = true, TextSize = 11, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, Parent = PagePalette }, "sub")
local Input = New("TextBox", { PlaceholderText = "Escribe un comando…  ej: Speed 50 · Fly 80 + Esp 300", Text = "", ClearTextOnFocus = false, Font = Enum.Font.Gotham,
	TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 0.35, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 2, Parent = PagePalette },
	{ corner(9), mkStroke(0.7), New("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
themed(Input, "BackgroundColor3", "panel"); themed(Input, "TextColor3", "text")
local Sugg = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 3, Parent = PagePalette },
	{ New("UIListLayout", { Padding = UDim.new(0, 3) }) })
local BtnRow = New("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 4, Parent = PagePalette },
	{ New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })
local BtnRun, BtnRepeat = button("▶ Ejecutar", BtnRow), button("↻ Repetir último", BtnRow); BtnRepeat.Size = UDim2.new(0, 140, 0, 28)
label({ Text = "HISTORIAL", Font = Enum.Font.GothamBold, TextSize = 11, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 5, Parent = PagePalette }, "sub")
local HistBox = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 6, Parent = PagePalette },
	{ New("UIListLayout", { Padding = UDim.new(0, 3) }) })

local function clearKids(f) for _, c in ipairs(f:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end end
function GT:_RefreshSuggestions()
	clearKids(Sugg)
	local word = (Input.Text:match("^%s*(%S*)") or ""):lower(); local list = {}
	local seen = {}
	for _, n in ipairs(self.Order) do
		if word == "" or n:sub(1, #word) == word then table.insert(list, n); seen[n] = true end
	end
	if word ~= "" then for _, n in ipairs(self.Order) do if not seen[n] and n:find(word, 1, true) then table.insert(list, n) end end end
	for i = 1, math.min(#list, 8) do
		local c = self.Commands[list[i]]
		local b = New("TextButton", { Text = "  " .. c.name .. "   ·   " .. rangeText(c), Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false, BackgroundTransparency = 0.6, Size = UDim2.new(1, 0, 0, 24), Parent = Sugg }, { corner(6) })
		themed(b, "BackgroundColor3", "panel"); themed(b, "TextColor3", "text")
		b.Activated:Connect(function() Input.Text = c.name .. " "; Input:CaptureFocus() end)
	end
end
function GT:_RefreshHistory()
	clearKids(HistBox)
	for i = #self.History, math.max(1, #self.History - 7), -1 do
		local line = self.History[i]
		local b = New("TextButton", { Text = "  ↻ " .. line, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			AutoButtonColor = false, BackgroundTransparency = 0.7, Size = UDim2.new(1, 0, 0, 22), Parent = HistBox }, { corner(6) })
		themed(b, "BackgroundColor3", "panel"); themed(b, "TextColor3", "sub")
		b.Activated:Connect(function() self:Run(line, "repeat") end)
	end
end
Input:GetPropertyChangedSignal("Text"):Connect(function() GT:_RefreshSuggestions() end)
Input.FocusLost:Connect(function(enter) if enter and Input.Text ~= "" then GT:Run(Input.Text, "palette"); Input.Text = "" end end)
BtnRun.Activated:Connect(function() if Input.Text ~= "" then GT:Run(Input.Text, "palette"); Input.Text = "" end end)
BtnRepeat.Activated:Connect(function() if GT._lastLine then GT:Run(GT._lastLine, "repeat") else GT:Notify("Aún no hay comandos en el historial", "warn", 2) end end)

-- ── Cambios: lo modificado, con botón Revertir por línea ──
local ChHead = New("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 0, Parent = PageChanges },
	{ New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })
local BtnPanic = button("🛑 Pánico (resetall)", ChHead); BtnPanic.Size = UDim2.new(0, 170, 0, 28); BtnPanic.BackgroundColor3 = Color3.fromRGB(220, 70, 85)
local BtnUndo = button("↩ Undo", ChHead); BtnUndo.Size = UDim2.new(0, 90, 0, 28)
BtnPanic.Activated:Connect(function() GT:ResetAll() end)
BtnUndo.Activated:Connect(function() GT:Undo() end)
function GT:_RefreshChanges()
	for _, c in ipairs(PageChanges:GetChildren()) do if c:GetAttribute("dyn") then c:Destroy() end end
	local n = 0
	for name, act in pairs(self.Active) do
		n = n + 1
		local row = New("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 0.55, LayoutOrder = n, Parent = PageChanges }, { corner(8) })
		row:SetAttribute("dyn", true); themed(row, "BackgroundColor3", "panel")
		label({ Text = name .. (act.value ~= true and act.value ~= "" and ("  →  " .. tostring(act.value)) or ""), Font = Enum.Font.GothamMedium,
			TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -100, 1, 0), Parent = row })
		local b = New("TextButton", { Text = "Revertir", Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, BackgroundTransparency = 0.3,
			Size = UDim2.new(0, 76, 0, 24), Position = UDim2.new(1, -84, 0, 6), Parent = row }, { corner(7) })
		themed(b, "BackgroundColor3", "accent"); themed(b, "TextColor3", "text")
		b.Activated:Connect(function() GT:Off(name) end)
	end
	if n == 0 then
		local l = label({ Text = "No hay cambios activos.", TextSize = 12, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 1, Parent = PageChanges }, "sub")
		l:SetAttribute("dyn", true)
	end
end
function GT:_Refresh()
	for _, fn in pairs(self._rows) do fn() end
	self:_RefreshChanges()
end

-- ── Ayuda: lista de TODOS los comandos de la A a la Z (menú: "help" · chat: ";help") ──
local HelpCount = label({ Text = "", Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1, Parent = PageHelp })
local HelpFilter = New("TextBox", { PlaceholderText = "Filtrar por nombre o descripción…", Text = "", ClearTextOnFocus = false, Font = Enum.Font.Gotham,
	TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 0.35, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 2, Parent = PageHelp },
	{ corner(9), mkStroke(0.7), New("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
themed(HelpFilter, "BackgroundColor3", "panel"); themed(HelpFilter, "TextColor3", "text")
local HelpCopy = button("📋 Copiar lista", PageHelp, 3); HelpCopy.Size = UDim2.new(0, 140, 0, 28)
label({ Text = "Toca un comando para pasarlo a la paleta. Alias entre paréntesis.", TextSize = 11, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 4, Parent = PageHelp }, "sub")

local function sortedNames(filter)
	local names = {}
	for n, c in pairs(GT.Commands) do
		if not filter or filter == "" or n:find(filter, 1, true) or (c.desc and c.desc:lower():find(filter, 1, true)) then table.insert(names, n) end
	end
	table.sort(names); return names
end
local function buildHelp()
	for _, c in ipairs(PageHelp:GetChildren()) do if c:GetAttribute("dyn") then c:Destroy() end end
	local names = sortedNames((HelpFilter.Text or ""):lower())
	HelpCount.Text = ("Comandos de la A a la Z  (%d)"):format(#names)
	local order, letter = 10, nil
	for _, n in ipairs(names) do
		local c = GT.Commands[n]; local L = n:sub(1, 1):upper()
		if L ~= letter then
			letter = L; order = order + 1
			local h = label({ Text = L, Font = Enum.Font.GothamBold, TextSize = 14, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = order, Parent = PageHelp }, "accent")
			h:SetAttribute("dyn", true)
		end
		order = order + 1
		local al = c.aliases and #c.aliases > 0 and ("  (" .. table.concat(c.aliases, ", ") .. ")") or ""
		local b = New("TextButton", { Text = "  " .. n .. al .. "   ·   " .. rangeText(c), Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = false, BackgroundTransparency = 0.65, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = order, Parent = PageHelp }, { corner(6) })
		b:SetAttribute("dyn", true); themed(b, "BackgroundColor3", "panel"); themed(b, "TextColor3", "text")
		b.Activated:Connect(function() Input.Text = n .. " "; GT:ShowPage("Paleta"); Input:CaptureFocus() end)
	end
end
function GT:_RefreshHelp() -- con "debounce": varios AddCommand seguidos reconstruyen una sola vez
	if self._helpPending then return end
	self._helpPending = true
	task.defer(function() self._helpPending = false; pcall(buildHelp) end)
end
function GT:ShowHelp() self:ShowPage("Ayuda"); if not self._open then self:OpenWindow() end; buildHelp() end
HelpFilter:GetPropertyChangedSignal("Text"):Connect(function() GT:_RefreshHelp() end)
HelpCopy.Activated:Connect(function()
	if setclipboard then setclipboard(table.concat(sortedNames(), "\n")); GT:Notify("Lista A–Z copiada al portapapeles", "ok")
	else GT:Notify("Tu executor no tiene setclipboard", "error") end
end)

-- ── Perfiles (writefile/readfile) ──
local PROFILE_DIR = "GameTools"
local function hasFS() return (writefile and readfile and isfile) and true or false end
local function c3t(c) return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) } end
local function t3c(t) return Color3.fromRGB(t[1], t[2], t[3]) end
function GT:Serialize()
	local d = { theme = self.Settings.Theme, accent = c3t(self.Settings.Accent), aliases = self.UserAlias,
		binds = { Toggle = self.Binds.Toggle.Name, Panic = self.Binds.Panic.Name }, custom = {}, esp = {}, active = {} }
	for k, line in pairs(self.CustomBinds) do d.custom[k.Name] = line end
	for team, col in pairs(self.Settings.EspColors) do d.esp[team] = c3t(col) end
	for n, a in pairs(self.Active) do if a.value ~= nil and typeof(a.value) ~= "table" then d.active[n] = a.value end end
	return d
end
function GT:Deserialize(d, applyActive)
	if type(d) ~= "table" then return false end
	if d.theme then self:SetTheme(d.theme, d.accent and t3c(d.accent)) end
	if d.aliases then self.UserAlias = d.aliases end
	if d.binds then for k, v in pairs(d.binds) do if Enum.KeyCode[v] then self.Binds[k] = Enum.KeyCode[v] end end end
	if d.custom then self.CustomBinds = {}; for k, line in pairs(d.custom) do if Enum.KeyCode[k] then self.CustomBinds[Enum.KeyCode[k]] = line end end end
	if d.esp then self.Settings.EspColors = {}; for team, col in pairs(d.esp) do self.Settings.EspColors[team] = t3c(col) end end
	if applyActive and d.active then for n, v in pairs(d.active) do self:Run(n .. " " .. (v == true and "" or tostring(v)), "profile") end end
	return true
end
function GT:SaveProfile(name)
	if not hasFS() then self:Notify("Tu executor no soporta writefile", "error"); return end
	name = (name ~= "" and name or "default")
	pcall(function() if makefolder and not isfolder(PROFILE_DIR) then makefolder(PROFILE_DIR) end end)
	local ok = pcall(writefile, PROFILE_DIR .. "/" .. name .. ".json", HttpService:JSONEncode(self:Serialize()))
	self:Notify(ok and ("Perfil «" .. name .. "» guardado") or "No se pudo guardar el perfil", ok and "ok" or "error")
end
function GT:LoadProfile(name)
	name = (name ~= "" and name or "default"); local path = PROFILE_DIR .. "/" .. name .. ".json"
	if not (hasFS() and isfile(path)) then self:Notify("No existe el perfil «" .. name .. "»", "warn"); return end
	local ok, d = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if ok and self:Deserialize(d, true) then self:Notify("Perfil «" .. name .. "» cargado", "ok") else self:Notify("Perfil dañado", "error") end
end
function GT:ExportProfile()
	local json = HttpService:JSONEncode(self:Serialize())
	if setclipboard then setclipboard(json); self:Notify("Perfil copiado al portapapeles", "ok") else self:Notify("Tu executor no tiene setclipboard", "error") end
end
function GT:ImportProfile(json)
	local ok, d = pcall(function() return HttpService:JSONDecode(json) end)
	if ok and self:Deserialize(d, true) then self:Notify("Perfil importado", "ok") else self:Notify("JSON inválido", "error") end
end

-- ── Ajustes ──
function GT:SetTheme(name, accent)
	if name and Themes[name] then self.Settings.Theme = name end
	if accent then self.Settings.Accent = accent end
	for i = #self._themed, 1, -1 do
		local t = self._themed[i]
		if t[1]:IsDescendantOf(Gui) then t[1][t[2]] = T(t[3]) else table.remove(self._themed, i) end
	end
	Grad.Color = ColorSequence.new(T("gradA"), T("gradB"))
	for _, fn in pairs(self._rows) do fn() end
end
local function sectionTitle(txt, order) label({ Text = txt, Font = Enum.Font.GothamBold, TextSize = 11, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = order, Parent = PageSettings }, "sub") end
local function rowFrame(order, h)
	return New("Frame", { Size = UDim2.new(1, 0, 0, h or 32), BackgroundTransparency = 1, LayoutOrder = order, Parent = PageSettings },
		{ New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), Wraps = true }) })
end
sectionTitle("TEMA Y ACENTO", 1)
do
	local r = rowFrame(2, 64)
	local bo, bc = button("Oscuro", r), button("Claro", r); bo.Size, bc.Size = UDim2.new(0, 80, 0, 28), UDim2.new(0, 80, 0, 28)
	bo.Activated:Connect(function() GT:SetTheme("Oscuro") end); bc.Activated:Connect(function() GT:SetTheme("Claro") end)
	for _, col in ipairs({ Color3.fromRGB(110, 140, 255), Color3.fromRGB(170, 110, 255), Color3.fromRGB(255, 110, 160), Color3.fromRGB(90, 220, 150), Color3.fromRGB(255, 170, 70), Color3.fromRGB(70, 200, 240) }) do
		local sw = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = col, Size = UDim2.new(0, 28, 0, 28), Parent = r }, { corner(14) })
		sw.Activated:Connect(function() GT:SetTheme(nil, col) end)
	end
end
sectionTitle("ATAJOS (pulsa el botón y luego la tecla)", 3)
do
	local r = rowFrame(4)
	local function bindBtn(action, txt)
		local b = button(txt .. ": " .. GT.Binds[action].Name, r); b.Size = UDim2.new(0, 190, 0, 28)
		b.Activated:Connect(function() GT._binding = { action = action, btn = b, txt = txt }; b.Text = "Pulsa una tecla…" end)
	end
	bindBtn("Toggle", "Abrir/cerrar"); bindBtn("Panic", "Pánico")
end
sectionTitle("ALIAS  (formato: alias=comando, ej. sp=speed)", 5)
do
	local r = rowFrame(6)
	local box = New("TextBox", { PlaceholderText = "alias=comando", Text = "", ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 12, BackgroundTransparency = 0.4,
		Size = UDim2.new(0, 190, 0, 28), Parent = r }, { corner(7) })
	themed(box, "BackgroundColor3", "panel"); themed(box, "TextColor3", "text")
	local add = button("Añadir", r); add.Size = UDim2.new(0, 70, 0, 28)
	add.Activated:Connect(function()
		local a, c = box.Text:match("^%s*(%S+)%s*=%s*(%S+)%s*$")
		if a and GT:Resolve(c) then GT.UserAlias[a:lower()] = GT:Resolve(c).name; GT:Notify("Alias «" .. a .. "» → " .. c, "ok"); box.Text = ""
		else GT:Notify("Formato inválido o comando inexistente", "warn") end
	end)
end
sectionTitle("PERFILES  (writefile/readfile · exportar/importar JSON)", 7)
do
	local r = rowFrame(8, 66)
	local box = New("TextBox", { PlaceholderText = "nombre del perfil o JSON a importar", Text = "", ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 12,
		BackgroundTransparency = 0.4, Size = UDim2.new(1, 0, 0, 28), Parent = r }, { corner(7) })
	themed(box, "BackgroundColor3", "panel"); themed(box, "TextColor3", "text")
	for _, d in ipairs({ { "Guardar", function() GT:SaveProfile(trim(box.Text)) end }, { "Cargar", function() GT:LoadProfile(trim(box.Text)) end },
		{ "Exportar", function() GT:ExportProfile() end }, { "Importar", function() GT:ImportProfile(box.Text) end } }) do
		local b = button(d[1], r); b.Size = UDim2.new(0, 84, 0, 28); b.Activated:Connect(d[2])
	end
end

-- Atajos de teclado (menú, pánico, personalizados con ";bind") + flechas del Spec
conn(UIS.InputBegan, function(i, gp)
	if GT._binding and i.UserInputType == Enum.UserInputType.Keyboard then
		local b = GT._binding; GT._binding = nil
		GT.Binds[b.action] = i.KeyCode; b.btn.Text = b.txt .. ": " .. i.KeyCode.Name; return
	end
	if gp or UIS:GetFocusedTextBox() or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if i.KeyCode == GT.Binds.Toggle then GT:ToggleWindow()
	elseif i.KeyCode == GT.Binds.Panic then GT:ResetAll()
	elseif GT.CustomBinds[i.KeyCode] then GT:Run(GT.CustomBinds[i.KeyCode], "bind")
	elseif GT.Spec and GT.Spec.target then
		if i.KeyCode == Enum.KeyCode.Left then GT.Spec.Step(-1) elseif i.KeyCode == Enum.KeyCode.Right then GT.Spec.Step(1) end
	end
end)

-- ═══ 7. CHAT CON ";" ═════════════════════════════════════════
-- Mismo parser que la paleta. Se usa un solo método según la versión de chat.
local function onChat(text)
	if type(text) == "string" and text:sub(1, 1) == ";" then GT:Run(text:sub(2), "chat") end
end
local usedTCS = pcall(function()
	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		conn(TextChatService.SendingMessage, function(msg) onChat(msg.Text) end)
	else error("chat antiguo") end
end)
if not usedTCS then conn(LP.Chatted, onChat) end

-- ═══ Plugins y auto-actualización ═══
function GT:LoadPlugin(src) -- URL (http…) o ruta del workspace
	local ok, err = pcall(function()
		local code = src:match("^https?://") and game:HttpGet(src) or readfile(src)
		local mod = loadstring(code)()
		if type(mod) == "function" then mod(self) elseif type(mod) == "table" and mod.Init then mod.Init(self) end
	end)
	self:Notify(ok and "Plugin cargado" or ("Plugin falló: " .. tostring(err)), ok and "ok" or "error", 4)
end
function GT:Update()
	if self.UpdateURL == "" then self:Notify("Configura GT.UpdateURL con tu URL raw de GitHub", "warn", 4); return end
	self:Destroy(); loadstring(game:HttpGet(self.UpdateURL))()
end

function GT:Destroy() -- cerrar menú: restaura TODO antes de desaparecer
	pcall(function() self:ResetAll() end)
	if self.Spec and self.Spec.Stop then pcall(self.Spec.Stop) end
	for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
	pcall(function() Blur:Destroy() end); pcall(function() Gui:Destroy() end)
	env.GameTools = nil
end

-- ═══ 8. SPEC (panel flotante de 4 botones) ═══════════════════
local Spec = { target = nil }; GT.Spec = Spec
local specPanel = New("Frame", { Visible = false, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -20), Size = UDim2.new(0, 250, 0, 96),
	BackgroundTransparency = 0.12, ZIndex = 20, Parent = Gui }, { corner(12), mkStroke(0.6) })
themed(specPanel, "BackgroundColor3", "bg")
local specScale = New("UIScale", { Scale = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and 0.85 or 1, Parent = specPanel })
local specInfo = label({ Text = "—", Font = Enum.Font.GothamMedium, TextSize = 12, Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(1, -20, 0, 34), TextWrapped = true, ZIndex = 21, Parent = specPanel })
local specHandle = New("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 20, Parent = specPanel }) -- zona para arrastrar
makeDraggable(specHandle, specPanel, specScale)
local function sBtn(txt, x, w)
	local b = New("TextButton", { Text = txt, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false, BackgroundTransparency = 0.25, ZIndex = 22,
		Size = UDim2.new(0, w, 0, 32), Position = UDim2.new(0, x, 1, -42), Parent = specPanel }, { corner(8) })
	themed(b, "BackgroundColor3", "accent"); themed(b, "TextColor3", "text"); return b
end
local sPrev, sNext, sTP, sClose = sBtn("<", 10, 40), sBtn(">", 56, 40), sBtn("TP to player", 102, 96), sBtn("Cerrar", 204, 38)
sClose.Size = UDim2.new(0, 38, 0, 32); sClose.TextSize = 11; sClose.Text = "✕"

local function specList()
	local l = {}
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(l, p) end end
	table.sort(l, function(a, b) return a.Name:lower() < b.Name:lower() end); return l
end
local function findPlayer(q)
	q = q:lower(); if q == "" then return nil end
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and (p.Name:lower() == q or p.DisplayName:lower() == q) then return p end end
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and (p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q) then return p end end
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and (p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true)) then return p end end
end
local function pointCamera()
	local ch = Spec.target and Spec.target.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if hum and cam().CameraSubject ~= hum then cam().CameraSubject = hum; cam().CameraType = Enum.CameraType.Custom end
end
function Spec.Set(p)
	Spec.target = p
	if Spec.charConn then Spec.charConn:Disconnect(); Spec.charConn = nil end
	if p then
		Spec.charConn = p.CharacterAdded:Connect(function() task.wait(0.4); pointCamera() end) -- sigue a su nuevo personaje
		pointCamera()
	end
end
function Spec.Step(dir, leaving)
	local l = specList(); local out = {}
	for _, p in ipairs(l) do if p ~= leaving then table.insert(out, p) end end
	if #out == 0 then GT:Notify("No hay más jugadores para espectear", "warn"); GT:Off("spec", true); return end
	local idx = 0
	for i, p in ipairs(out) do if p == Spec.target then idx = i end end
	if idx == 0 then idx = (dir > 0) and 0 or 1 end
	Spec.Set(out[((idx - 1 + dir) % #out) + 1])
end
function Spec.Stop()
	if Spec.charConn then Spec.charConn:Disconnect(); Spec.charConn = nil end
	Spec.target = nil; specPanel.Visible = false
	local h = getHum()
	if h and cam() then cam().CameraSubject = h; cam().CameraType = Enum.CameraType.Custom end
end
function Spec.TP()
	local t = Spec.target and Spec.target.Character and Spec.target.Character:FindFirstChild("HumanoidRootPart")
	local me = getRoot()
	if not (t and me) then GT:Notify("No se puede teletransportar ahora", "warn"); return end
	local prev = me.CFrame
	me.CFrame = t.CFrame * CFrame.new(3, 0, 2) -- pequeño desplazamiento para no quedar dentro
	GT:PushAction("tp to " .. Spec.target.Name, function() local r = getRoot(); if r then r.CFrame = prev end end) -- ";back" lo revierte
end
sPrev.Activated:Connect(function() Spec.Step(-1) end)
sNext.Activated:Connect(function() Spec.Step(1) end)
sTP.Activated:Connect(Spec.TP)
sClose.Activated:Connect(function() GT:Off("spec") end)
conn(Players.PlayerRemoving, function(p) if Spec.target == p then Spec.Step(1, p) end end)
conn(RunService.RenderStepped, function() -- panel en vivo: nombre, vida, distancia
	if not Spec.target then return end
	local p = Spec.target; local ch = p.Character; local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local r, me = ch and ch:FindFirstChild("HumanoidRootPart"), getRoot()
	if hum and r then
		local dist = me and math.floor((r.Position - me.Position).Magnitude) or 0
		specInfo.Text = ("%s (@%s)\n❤ %d/%d  ·  📏 %d studs"):format(p.DisplayName, p.Name, math.floor(hum.Health), math.floor(hum.MaxHealth), dist)
		pointCamera()
	else specInfo.Text = p.DisplayName .. "\nreapareciendo…" end
end)

GT:AddCommand("spec", {
	section = "Cámara", kind = "text", usage = "<jugador>", desc = "Espectea a un jugador (panel de 4 botones)",
	apply = function(arg, store)
		local p = findPlayer(arg or "") or specList()[1]
		if not p then error("no hay otros jugadores") end
		Rev.Save(store, "subject", cam().CameraSubject); Rev.Save(store, "ctype", cam().CameraType)
		Spec.Set(p); specPanel.Visible = true
	end,
	revert = function(store)
		Spec.Stop()
		local s = Rev.Get(store, "subject")
		if s and s.Parent then cam().CameraSubject = s end
	end,
})

-- ═══ 9. COMANDOS DE EJEMPLO (patrón para los demás bloques) ══
GT:AddCommand("speed", { section = "Movimiento", min = 0, max = 200, default = 32, aliases = { "ws" }, scope = "char", desc = "Velocidad al caminar",
	apply = function(v, store)
		Rev.ClearConns(store)
		local h = getHum(); if h then Rev.Save(store, "ws", h.WalkSpeed) end
		Rev.Conn(store, RunService.Heartbeat, function() local hh = getHum(); if hh then hh.WalkSpeed = v end end)
	end,
	revert = function(store) local h = getHum(); local o = Rev.Get(store, "ws"); if h and o then h.WalkSpeed = o end end })

GT:AddCommand("jump", { section = "Movimiento", min = 0, max = 300, default = 70, scope = "char", desc = "Potencia de salto",
	apply = function(v, store)
		Rev.ClearConns(store)
		local h = getHum(); if h then Rev.Save(store, "jp", h.JumpPower); Rev.Save(store, "jh", h.JumpHeight); Rev.Save(store, "ujp", h.UseJumpPower) end
		Rev.Conn(store, RunService.Heartbeat, function()
			local hh = getHum(); if not hh then return end
			if hh.UseJumpPower then hh.JumpPower = v else hh.JumpHeight = v * v / (2 * Workspace.Gravity) end
		end)
	end,
	revert = function(store)
		local h = getHum(); if not h then return end
		if Rev.Get(store, "jp") then h.JumpPower = Rev.Get(store, "jp") end
		if Rev.Get(store, "jh") then h.JumpHeight = Rev.Get(store, "jh") end
	end })

GT:AddCommand("fov", { section = "Cámara", min = 30, max = 120, default = 90, desc = "Campo de visión",
	apply = function(v, store)
		Rev.ClearConns(store); Rev.Save(store, "fov", cam().FieldOfView)
		Rev.Conn(store, RunService.RenderStepped, function() cam().FieldOfView = v end)
	end,
	revert = function(store) cam().FieldOfView = Rev.Get(store, "fov") or 70 end })

GT:AddToggle("fullbright", { section = "Visuales", desc = "Iluminación completa",
	apply = function(_, store)
		for _, k in ipairs({ "Brightness", "Ambient", "OutdoorAmbient", "GlobalShadows", "ClockTime" }) do Rev.Save(store, k, Lighting[k]) end
		Rev.Conn(store, RunService.RenderStepped, function()
			Lighting.Brightness = 2; Lighting.Ambient = Color3.new(1, 1, 1); Lighting.OutdoorAmbient = Color3.new(1, 1, 1); Lighting.GlobalShadows = false
		end)
	end,
	revert = function(store) for _, k in ipairs({ "Brightness", "Ambient", "OutdoorAmbient", "GlobalShadows", "ClockTime" }) do Lighting[k] = Rev.Get(store, k) end end })

-- ═══ Comandos globales (Sistema) ═══
local S = "Sistema"
GT:AddCommand("undo", { section = S, desc = "Deshace la última acción", apply = function() GT:Undo(false) end })
GT:AddCommand("back", { section = S, desc = "Revierte la última acción puntual (tp…)", apply = function() GT:Undo(true) end })
GT:AddCommand("reset", { section = S, kind = "action", args = true, usage = "<nombre>", desc = "Restaura un comando concreto",
	apply = function(arg) local c = GT:Resolve(arg or ""); if c then GT:Off(c.name) else GT:Notify("Comando desconocido", "warn") end end })
GT:AddCommand("resetall", { section = S, aliases = { "panic" }, desc = "Botón de pánico: restaura todo", apply = function() GT:ResetAll() end })
GT:AddCommand("changes", { section = S, desc = "Lista lo modificado", apply = function() GT:ShowPage("Cambios"); GT:OpenWindow() end })
GT:AddCommand("cmds", { section = S, desc = "Lista todos los comandos", apply = function() GT:ShowPage("Paleta"); GT:OpenWindow(); Input.Text = ""; GT:_RefreshSuggestions() end })
GT:AddCommand("help", { section = S, kind = "action", args = true, usage = "[nombre]", desc = "Lista A–Z de todos los comandos (o explica uno)",
	apply = function(arg)
		arg = trim(arg or "")
		if arg == "" then GT:ShowHelp(); return end
		local c = GT:Resolve(arg)
		if not c then GT:Notify("Comando desconocido: " .. arg .. " (usa «help» para ver la lista)", "warn"); return end
		GT:Notify(c.name .. ": " .. (c.desc or "sin descripción") .. "\n" .. rangeText(c) .. (c.aliases and (" · alias: " .. table.concat(c.aliases, ", ")) or ""), "info", 7)
	end })
GT:AddCommand("history", { section = S, desc = "Abre el historial", apply = function() GT:ShowPage("Paleta"); GT:OpenWindow(); GT:_RefreshHistory() end })
GT:AddCommand("theme", { section = S, kind = "action", args = true, usage = "oscuro|claro", desc = "Cambia el tema",
	apply = function(arg) local n = (arg or ""):lower() == "claro" and "Claro" or "Oscuro"; GT:SetTheme(n) end })
GT:AddCommand("profile", { section = S, kind = "action", args = true, usage = "save|load <nombre>", desc = "Guarda o carga un perfil",
	apply = function(arg)
		local a, n = (arg or ""):match("^(%S+)%s*(.*)$")
		if a == "save" then GT:SaveProfile(n) elseif a == "load" then GT:LoadProfile(n) else GT:Notify("Uso: profile save|load nombre", "warn") end
	end })
GT:AddCommand("bind", { section = S, kind = "action", args = true, usage = "<tecla> <comando>", desc = "Atajo de teclado a un comando",
	apply = function(arg)
		local k, line = (arg or ""):match("^(%S+)%s+(.+)$")
		local kc = k and Enum.KeyCode[k:sub(1, 1):upper() .. k:sub(2)] or (k and Enum.KeyCode[k:upper()])
		if kc and line then GT.CustomBinds[kc] = line; GT:Notify("Atajo " .. kc.Name .. " → " .. line, "ok") else GT:Notify("Uso: bind F5 speed 50", "warn") end
	end })
GT:AddCommand("plugin", { section = S, kind = "action", args = true, usage = "<url|archivo>", desc = "Carga un módulo", apply = function(arg) GT:LoadPlugin(arg or "") end })

-- ═══ ARRANQUE ═══
GT._uiReady = true
for _, n in ipairs(GT.Order) do GT:_AddRow(GT.Commands[n]) end   -- filas de comandos registrados antes de la UI
GT:SetTheme()
GT:_Refresh(); GT:_RefreshSuggestions(); GT:_RefreshHistory(); GT:_RefreshHelp()
GT:ShowPage("Paleta"); GT:OpenWindow()
GT:Notify("Game Tools listo · RightShift abre/cierra · «help» (o ;help en el chat) lista todos los comandos de la A a la Z", "ok", 5)
GT:Notify("Aviso: los mensajes con «;» pueden verlos otros jugadores. Usa la paleta para ser discreto.", "warn", 6)

-- ═══════════════ BLOQUE 2: MOVIMIENTO Y PERSONAJE ═══════════════
do
--[[
════════════════════════════════════════════════════════════════
  GAME TOOLS — BLOQUE 2: MOVIMIENTO Y PERSONAJE  (35 comandos)
  Ejecútalo DESPUÉS del Bloque 1 (necesita getgenv().GameTools).
  Movimiento (24): fly noclip ctp tp wp grav nofall spin vehiclefly infjump bhop
    float walkonwater dash airwalk climbspeed sit lay platform swimspeed
    hipheight autojump antisit freeze   (speed y jump ya están en el Bloque 1)
  Personaje (11): size animspeed noanim invis ghost trail hatsoff rainbow
    emote dance freezeanim
  Todo es local y cada comando guarda lo original y se revierte con
  ";un<nombre>", "<nombre> off", ";undo", ";back" o resetall.
════════════════════════════════════════════════════════════════
]]

local env = (getgenv and getgenv()) or _G
local GT = env.GameTools
assert(GT, "Game Tools: ejecuta primero el Bloque 1 (núcleo)")

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Workspace  = game:GetService("Workspace")
local LP         = Players.LocalPlayer
local Rev        = GT.Rev
local getHum, getRoot, cam, trim = GT.Util.getHum, GT.Util.getRoot, GT.Util.cam, GT.Util.trim

-- ═══ Utilidades compartidas ═════════════════════════════════
local function findPlayer(q)
	q = (q or ""):lower(); if q == "" then return nil end
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and (p.Name:lower() == q or p.DisplayName:lower() == q) then return p end end
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and (p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q) then return p end end
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and (p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true)) then return p end end
end
local function newPart(name, size)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Anchored, p.CanCollide, p.Transparency, p.CastShadow = name, size, true, true, 1, false
	p.Parent = Workspace; return p
end
local function killPlat(store) if store.plat then store.plat:Destroy(); store.plat = nil end end
local function feetY(root, hum) return root.Position.Y - hum.HipHeight - root.Size.Y / 2 end

-- Dirección de vuelo relativa a la cámara (+ Espacio sube, Ctrl baja en PC)
local function flyDir(hum)
	local c = cam().CFrame
	local look, right = c.LookVector, c.RightVector
	local lf, rf = Vector3.new(look.X, 0, look.Z), Vector3.new(right.X, 0, right.Z)
	lf = lf.Magnitude > 0.01 and lf.Unit or Vector3.zero; rf = rf.Magnitude > 0.01 and rf.Unit or Vector3.zero
	local md = hum.MoveDirection
	local d = look * md:Dot(lf) + right * md:Dot(rf)
	if UIS:IsKeyDown(Enum.KeyCode.Space) then d = d + Vector3.new(0, 1, 0) end
	if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then d = d - Vector3.new(0, 1, 0) end
	return d
end

local M, P = "Movimiento", "Personaje"

-- ═══ MOVIMIENTO ═════════════════════════════════════════════
GT:AddCommand("fly", { section = M, min = 10, max = 300, default = 60, scope = "char", desc = "Volar (cámara dirige; Espacio/Ctrl suben/bajan)",
	apply = function(v, store)
		store.speed = v
		if store.bv then return end -- reaplicar solo cambia la velocidad
		local hum, root = getHum(), getRoot()
		if not (hum and root) then error("sin personaje", 0) end
		Rev.Save(store, "ps", hum.PlatformStand)
		hum.PlatformStand = true
		store.bv = Instance.new("BodyVelocity"); store.bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); store.bv.Velocity = Vector3.zero; store.bv.Parent = root
		store.bg = Instance.new("BodyGyro"); store.bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9); store.bg.P = 9e4; store.bg.CFrame = root.CFrame; store.bg.Parent = root
		Rev.Conn(store, RunService.Heartbeat, function()
			local h, r = getHum(), getRoot()
			if not (h and r and store.bv and store.bv.Parent) then return end
			local d = flyDir(h)
			store.bv.Velocity = d.Magnitude > 0 and d.Unit * store.speed or Vector3.zero
			store.bg.CFrame = cam().CFrame
			h.PlatformStand = true
		end)
	end,
	revert = function(store)
		if store.bv then store.bv:Destroy() end
		if store.bg then store.bg:Destroy() end
		local h = getHum(); if h then h.PlatformStand = Rev.Get(store, "ps") or false end
	end })

GT:AddToggle("noclip", { section = M, scope = "char", desc = "Atravesar paredes",
	apply = function(_, store)
		store.cc = {}
		Rev.Conn(store, RunService.Stepped, function()
			local c = LP.Character; if not c then return end
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then store.cc[p] = true; p.CanCollide = false end
			end
		end)
	end,
	revert = function(store) for p in pairs(store.cc or {}) do if p.Parent then p.CanCollide = true end end end })

GT:AddToggle("ctp", { section = M, desc = "Click-teleport (PC: Ctrl+clic · móvil: toca el mundo)",
	apply = function(_, store)
		local mouse = LP:GetMouse()
		local function go(pos)
			local r = getRoot(); if not r then return end
			local prev = r.CFrame
			r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
			GT:PushAction("ctp", function() local rr = getRoot(); if rr then rr.CFrame = prev end end) -- ";back"
		end
		Rev.Conn(store, mouse.Button1Down, function()
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) and mouse.Hit then go(mouse.Hit.Position) end
		end)
		Rev.Conn(store, UIS.TouchTapInWorld, function(pos, processed)
			if processed then return end
			local ray = cam():ViewportPointToRay(pos.X, pos.Y)
			local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { LP.Character }
			local res = Workspace:Raycast(ray.Origin, ray.Direction * 2000, rp)
			if res then go(res.Position) end
		end)
	end,
	revert = function() end })

GT:AddCommand("tp", { section = M, kind = "action", args = true, usage = "<jugador>", desc = "Teletransporte a un jugador (;back vuelve)",
	apply = function(arg)
		local p = findPlayer(arg)
		local t = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		local r = getRoot()
		if not t then error("jugador no encontrado: " .. tostring(arg), 0) end
		if not r then error("sin personaje", 0) end
		local prev = r.CFrame
		r.CFrame = t.CFrame * CFrame.new(3, 0, 2)
		return function() local rr = getRoot(); if rr then rr.CFrame = prev end end
	end })

GT.Waypoints = GT.Waypoints or {}
GT:AddCommand("wp", { section = M, kind = "action", args = true, usage = "save|go|del|list <nombre>", desc = "Waypoints guardados",
	apply = function(arg)
		local sub, name = trim(arg or ""):match("^(%S*)%s*(.*)$")
		sub = sub:lower(); if name == "" then name = "1" end
		local r = getRoot()
		if sub == "save" or sub == "set" then
			if not r then error("sin personaje", 0) end
			GT.Waypoints[name] = r.CFrame; GT:Notify("Waypoint «" .. name .. "» guardado", "ok", 2)
		elseif sub == "go" or sub == "tp" then
			local cf = GT.Waypoints[name]
			if not cf then error("no existe el waypoint «" .. name .. "»", 0) end
			if not r then error("sin personaje", 0) end
			local prev = r.CFrame; r.CFrame = cf
			return function() local rr = getRoot(); if rr then rr.CFrame = prev end end
		elseif sub == "del" then GT.Waypoints[name] = nil; GT:Notify("Waypoint «" .. name .. "» borrado", "ok", 2)
		elseif sub == "list" then
			local n = {}; for k in pairs(GT.Waypoints) do table.insert(n, k) end; table.sort(n)
			GT:Notify(#n > 0 and ("Waypoints: " .. table.concat(n, ", ")) or "Sin waypoints guardados", "info", 4)
		else GT:Notify("Uso: wp save|go|del|list nombre", "warn") end
	end })

GT:AddCommand("grav", { section = M, min = 0, max = 500, default = 50, desc = "Gravedad del mundo",
	apply = function(v, store)
		Rev.ClearConns(store); Rev.Save(store, "g", Workspace.Gravity)
		Rev.Conn(store, RunService.Heartbeat, function() Workspace.Gravity = v end)
	end,
	revert = function(store) Workspace.Gravity = Rev.Get(store, "g") or 196.2 end })

GT:AddToggle("nofall", { section = M, scope = "char", desc = "Sin daño por caída (limita la velocidad de caída)",
	apply = function(_, store)
		Rev.Conn(store, RunService.Heartbeat, function()
			local r = getRoot(); if not r then return end
			local v = r.AssemblyLinearVelocity
			if v.Y < -50 then r.AssemblyLinearVelocity = Vector3.new(v.X, -50, v.Z) end
		end)
	end,
	revert = function() end })

GT:AddCommand("spin", { section = M, min = 1, max = 100, default = 20, scope = "char", desc = "Girar sobre ti mismo",
	apply = function(v, store)
		local r = getRoot(); if not r then error("sin personaje", 0) end
		if not store.bav then
			store.bav = Instance.new("BodyAngularVelocity"); store.bav.MaxTorque = Vector3.new(0, 9e9, 0); store.bav.P = 1e5; store.bav.Parent = r
		end
		store.bav.AngularVelocity = Vector3.new(0, v, 0)
	end,
	revert = function(store) if store.bav then store.bav:Destroy() end end })

GT:AddCommand("vehiclefly", { section = M, min = 1, max = 300, default = 50, aliases = { "vf" }, desc = "Volar el vehículo en el que estás sentado",
	apply = function(v, store)
		store.speed = v
		if store.on then return end
		store.on = true
		Rev.Conn(store, RunService.Heartbeat, function()
			local h = getHum(); local seat = h and h.SeatPart
			if not seat then return end
			local part = seat.AssemblyRootPart or seat
			local d = flyDir(h)
			part.AssemblyLinearVelocity = d.Magnitude > 0 and d.Unit * store.speed or Vector3.zero
			part.AssemblyAngularVelocity = Vector3.zero
		end)
		local h = getHum(); if not (h and h.SeatPart) then GT:Notify("Siéntate en un vehículo para volar", "warn") end
	end,
	revert = function()
		local h = getHum(); local seat = h and h.SeatPart
		if seat then (seat.AssemblyRootPart or seat).AssemblyLinearVelocity = Vector3.zero end
	end })

GT:AddToggle("infjump", { section = M, desc = "Salto infinito",
	apply = function(_, store)
		Rev.Conn(store, UIS.JumpRequest, function() local h = getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end)
	end,
	revert = function() end })

GT:AddToggle("bhop", { section = M, desc = "Bunny hop: salta solo al mantener Espacio",
	apply = function(_, store)
		Rev.Conn(store, RunService.Heartbeat, function()
			local h = getHum()
			if h and UIS:IsKeyDown(Enum.KeyCode.Space) and h.FloorMaterial ~= Enum.Material.Air then h:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end,
	revert = function() end })

GT:AddToggle("autojump", { section = M, desc = "Salta solo mientras caminas",
	apply = function(_, store)
		Rev.Conn(store, RunService.Heartbeat, function()
			local h = getHum()
			if h and h.MoveDirection.Magnitude > 0 and h.FloorMaterial ~= Enum.Material.Air then h:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end,
	revert = function() end })

GT:AddCommand("float", { section = M, min = 0, max = 200, default = 10, desc = "Flotar a una altura sobre el suelo",
	apply = function(v, store)
		local r, h = getRoot(), getHum(); if not (r and h) then error("sin personaje", 0) end
		local hh = h.HipHeight + r.Size.Y / 2
		store.base = store.base or feetY(r, h)
		store.y = store.base + v - 0.5
		if not store.plat then
			store.plat = newPart("GT_Float", Vector3.new(14, 1, 14))
			Rev.Conn(store, RunService.Heartbeat, function()
				local rr = getRoot(); if rr and store.plat then store.plat.CFrame = CFrame.new(rr.Position.X, store.y, rr.Position.Z) end
			end)
		end
		local cf = r.CFrame
		r.CFrame = CFrame.new(cf.X, store.base + v + hh, cf.Z) * (cf - cf.Position)
	end,
	revert = function(store) killPlat(store) end })

GT:AddToggle("walkonwater", { section = M, desc = "Caminar sobre el agua",
	apply = function(_, store)
		store.plat = newPart("GT_Water", Vector3.new(12, 1, 12))
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.IgnoreWater = false
		Rev.Conn(store, RunService.Heartbeat, function()
			local r = getRoot(); if not (r and store.plat) then return end
			rp.FilterDescendantsInstances = { LP.Character, store.plat }
			local res = Workspace:Raycast(r.Position, Vector3.new(0, -12, 0), rp)
			if res and res.Material == Enum.Material.Water then store.plat.CFrame = CFrame.new(r.Position.X, res.Position.Y - 0.5, r.Position.Z)
			else store.plat.CFrame = CFrame.new(0, -5e4, 0) end
		end)
	end,
	revert = function(store) killPlat(store) end })

GT:AddCommand("dash", { section = M, kind = "action", args = true, min = 10, max = 300, default = 80, usage = "<fuerza>", desc = "Impulso rápido hacia donde miras",
	apply = function(v)
		local r, h = getRoot(), getHum(); if not (r and h) then error("sin personaje", 0) end
		local dir = h.MoveDirection.Magnitude > 0 and h.MoveDirection or r.CFrame.LookVector
		r.AssemblyLinearVelocity = Vector3.new(dir.X, 0.15, dir.Z).Unit * v
	end })

GT:AddToggle("airwalk", { section = M, desc = "Caminar en el aire (Espacio sube · Ctrl baja)",
	apply = function(_, store)
		local r, h = getRoot(), getHum(); if not (r and h) then error("sin personaje", 0) end
		store.plat = newPart("GT_Air", Vector3.new(10, 1, 10)); store.y = feetY(r, h) - 0.5
		Rev.Conn(store, RunService.Heartbeat, function()
			local rr = getRoot(); if not (rr and store.plat) then return end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then store.y = store.y + 0.3 elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) then store.y = store.y - 0.3 end
			store.plat.CFrame = CFrame.new(rr.Position.X, store.y, rr.Position.Z)
		end)
	end,
	revert = function(store) killPlat(store) end })

GT:AddToggle("platform", { section = M, desc = "Plataforma fija bajo tus pies",
	apply = function(_, store)
		local r, h = getRoot(), getHum(); if not (r and h) then error("sin personaje", 0) end
		store.plat = newPart("GT_Platform", Vector3.new(10, 1, 10))
		store.plat.CFrame = CFrame.new(r.Position.X, feetY(r, h) - 0.5, r.Position.Z); store.plat.Transparency = 0.6
	end,
	revert = function(store) killPlat(store) end })

-- climbspeed / swimspeed: cambian WalkSpeed solo mientras trepas o nadas
local function stateSpeed(state)
	return function(v, store)
		store.speed = v
		if store.on then return end
		store.on = true
		Rev.Conn(store, RunService.Heartbeat, function()
			local h = getHum(); if not h then return end
			if h:GetState() == state then store.base = store.base or h.WalkSpeed; h.WalkSpeed = store.speed
			elseif store.base then h.WalkSpeed = store.base; store.base = nil end
		end)
	end
end
local function stateRevert(store) local h = getHum(); if h and store.base then h.WalkSpeed = store.base end end
GT:AddCommand("climbspeed", { section = M, min = 1, max = 100, default = 30, scope = "char", desc = "Velocidad al trepar",
	apply = stateSpeed(Enum.HumanoidStateType.Climbing), revert = stateRevert })
GT:AddCommand("swimspeed", { section = M, min = 1, max = 100, default = 40, scope = "char", desc = "Velocidad al nadar",
	apply = stateSpeed(Enum.HumanoidStateType.Swimming), revert = stateRevert })

GT:AddCommand("sit", { section = M, kind = "action", desc = "Sentarte (;back te levanta)",
	apply = function()
		local h = getHum(); if not h then error("sin personaje", 0) end
		h.Sit = true
		return function() local hh = getHum(); if hh then hh.Sit = false end end
	end })

GT:AddToggle("lay", { section = M, scope = "char", desc = "Tumbarte en el suelo",
	apply = function(_, store)
		local r, h = getRoot(), getHum(); if not (r and h) then error("sin personaje", 0) end
		local cf = r.CFrame
		store.yaw = select(2, cf:ToOrientation()); store.pos = cf.Position
		Rev.Save(store, "ps", h.PlatformStand)
		h.PlatformStand = true
		local lay = CFrame.new(cf.Position) * CFrame.Angles(0, store.yaw, 0) * CFrame.Angles(math.rad(-90), 0, 0)
		r.CFrame = lay
		store.gyro = Instance.new("BodyGyro"); store.gyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9); store.gyro.CFrame = lay; store.gyro.Parent = r
	end,
	revert = function(store)
		if store.gyro then store.gyro:Destroy() end
		local r, h = getRoot(), getHum()
		if h then h.PlatformStand = Rev.Get(store, "ps") or false end
		if r and store.pos then r.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, store.yaw or 0, 0) end
	end })

GT:AddCommand("hipheight", { section = M, min = 0, max = 50, default = 5, scope = "char", desc = "Altura de cadera (te eleva sobre el suelo)",
	apply = function(v, store)
		Rev.ClearConns(store)
		local h = getHum(); if h then Rev.Save(store, "hh", h.HipHeight) end
		Rev.Conn(store, RunService.Heartbeat, function() local hh = getHum(); if hh then hh.HipHeight = v end end)
	end,
	revert = function(store) local h = getHum(); local o = Rev.Get(store, "hh"); if h and o then h.HipHeight = o end end })

GT:AddToggle("antisit", { section = M, scope = "char", desc = "Evita que te sienten",
	apply = function(_, store)
		local h = getHum(); if not h then error("sin personaje", 0) end
		Rev.Save(store, "seated", h:GetStateEnabled(Enum.HumanoidStateType.Seated))
		h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
		Rev.Conn(store, RunService.Heartbeat, function() local hh = getHum(); if hh and hh.Sit then hh.Sit = false end end)
	end,
	revert = function(store)
		local h = getHum(); if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, Rev.Get(store, "seated") ~= false) end
	end })

GT:AddToggle("freeze", { section = M, scope = "char", desc = "Congelarte en el sitio",
	apply = function(_, store)
		local r = getRoot(); if not r then error("sin personaje", 0) end
		Rev.Save(store, "anch", r.Anchored); r.Anchored = true
	end,
	revert = function(store) local r = getRoot(); if r then r.Anchored = Rev.Get(store, "anch") or false end end })

-- ═══ PERSONAJE ══════════════════════════════════════════════
local SCALES = { "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" }
GT:AddCommand("size", { section = P, min = 0.3, max = 5, default = 2, scope = "char", desc = "Tamaño del personaje (solo R15)",
	apply = function(v, store)
		local h = getHum(); local found = false
		for _, n in ipairs(SCALES) do
			local nv = h and h:FindFirstChild(n)
			if nv then Rev.Save(store, n, nv.Value); nv.Value = v; found = true end
		end
		if not found then error("size solo funciona con personajes R15 que tengan escalas", 0) end
	end,
	revert = function(store)
		local h = getHum(); if not h then return end
		for _, n in ipairs(SCALES) do local nv = h:FindFirstChild(n); local o = Rev.Get(store, n); if nv and o then nv.Value = o end end
	end })

local function trackRestore() local h = getHum(); if h then for _, t in ipairs(h:GetPlayingAnimationTracks()) do t:AdjustSpeed(1) end end end
GT:AddCommand("animspeed", { section = P, min = 0, max = 10, default = 2, desc = "Velocidad de las animaciones",
	apply = function(v, store)
		store.vv = v
		if store.on then return end
		store.on = true
		Rev.Conn(store, RunService.Heartbeat, function()
			local h = getHum(); if not h then return end
			for _, t in ipairs(h:GetPlayingAnimationTracks()) do t:AdjustSpeed(store.vv) end
		end)
	end,
	revert = trackRestore })
GT:AddToggle("freezeanim", { section = P, desc = "Congela la animación actual",
	apply = function(_, store)
		Rev.Conn(store, RunService.Heartbeat, function()
			local h = getHum(); if not h then return end
			for _, t in ipairs(h:GetPlayingAnimationTracks()) do t:AdjustSpeed(0) end
		end)
	end,
	revert = trackRestore })

GT:AddToggle("noanim", { section = P, scope = "char", desc = "Desactiva el script de animaciones (pose rígida)",
	apply = function(_, store)
		local a = LP.Character and LP.Character:FindFirstChild("Animate")
		if a then Rev.Save(store, "dis", a.Disabled); a.Disabled = true end
		Rev.Conn(store, RunService.Heartbeat, function()
			local h = getHum(); if not h then return end
			for _, t in ipairs(h:GetPlayingAnimationTracks()) do t:Stop(0) end
		end)
	end,
	revert = function(store)
		local a = LP.Character and LP.Character:FindFirstChild("Animate")
		if a and Rev.Get(store, "dis") ~= nil then a.Disabled = Rev.Get(store, "dis") end
	end })

-- invis / ghost: transparencia local con originales guardados
local function setTrans(store, v)
	store.tr = store.tr or {}
	local c = LP.Character; if not c then return end
	for _, d in ipairs(c:GetDescendants()) do
		if (d:IsA("BasePart") or d:IsA("Decal")) and d.Name ~= "HumanoidRootPart" then
			if store.tr[d] == nil then store.tr[d] = d.Transparency end
			d.Transparency = v
		end
	end
end
local function transApply(v, store)
	store.v = v; setTrans(store, v)
	if store.on then return end
	store.on = true
	local c = LP.Character
	if c then Rev.Conn(store, c.DescendantAdded, function() task.defer(setTrans, store, store.v) end) end
end
local function transRevert(store) for d, o in pairs(store.tr or {}) do if d.Parent then d.Transparency = o end end end
GT:AddCommand("invis", { section = P, kind = "toggle", scope = "char", desc = "Te ves invisible (solo en tu cliente)",
	apply = function(_, store) transApply(1, store) end, revert = transRevert })
GT:AddCommand("ghost", { section = P, min = 0, max = 0.95, default = 0.5, scope = "char", desc = "Transparencia del personaje",
	apply = transApply, revert = transRevert })

local COLORS = { rojo = "FF3B3B", red = "FF3B3B", azul = "3B82FF", blue = "3B82FF", verde = "3BDB6E", green = "3BDB6E", amarillo = "FFD93B", yellow = "FFD93B",
	naranja = "FF9A3B", orange = "FF9A3B", rosa = "FF6EB4", pink = "FF6EB4", morado = "A855F7", purple = "A855F7", blanco = "FFFFFF", white = "FFFFFF",
	negro = "111111", black = "111111", cyan = "22D3EE", celeste = "22D3EE" }
local function parseColor(s)
	s = trim(s or ""):lower():gsub("^#", "")
	local hex = COLORS[s] or s
	local ok, c = pcall(Color3.fromHex, hex)
	return ok and c or Color3.fromRGB(59, 130, 255)
end
GT:AddCommand("trail", { section = P, kind = "text", usage = "<color o #hex>", scope = "char", desc = "Estela de color tras de ti",
	apply = function(arg, store)
		local r = getRoot(); if not r then error("sin personaje", 0) end
		local col = parseColor(arg)
		if not store.trail then
			local a0 = Instance.new("Attachment"); a0.Position = Vector3.new(0, 1, 0); a0.Parent = r
			local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(0, -1, 0); a1.Parent = r
			local t = Instance.new("Trail"); t.Attachment0, t.Attachment1, t.Lifetime = a0, a1, 0.8
			t.Transparency = NumberSequence.new(0, 1); t.Parent = r
			store.trail, store.a0, store.a1 = t, a0, a1
		end
		store.trail.Color = ColorSequence.new(col)
	end,
	revert = function(store)
		for _, k in ipairs({ "trail", "a0", "a1" }) do if store[k] then store[k]:Destroy() end end
	end })

GT:AddToggle("hatsoff", { section = P, scope = "char", desc = "Oculta tus accesorios (se devuelven al revertir)",
	apply = function(_, store)
		local c = LP.Character; if not c then error("sin personaje", 0) end
		for _, a in ipairs(c:GetChildren()) do if a:IsA("Accessory") then Rev.Hide(store, a) end end
		Rev.Conn(store, c.ChildAdded, function(a) if a:IsA("Accessory") then task.defer(Rev.Hide, store, a) end end)
	end,
	revert = function() end }) -- el gestor devuelve lo oculto a su lugar

GT:AddToggle("rainbow", { section = P, scope = "char", desc = "Colores arcoíris en tu personaje",
	apply = function(_, store)
		store.col, store.parts, store.t = {}, {}, 0
		Rev.Conn(store, RunService.Heartbeat, function()
			local c = LP.Character; if not c then return end
			if tick() - store.t > 1 then
				store.t = tick(); store.parts = {}
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
						if store.col[p] == nil then store.col[p] = p.Color end
						table.insert(store.parts, p)
					end
				end
			end
			local col = Color3.fromHSV((tick() % 5) / 5, 1, 1)
			for _, p in ipairs(store.parts) do if p.Parent then p.Color = col end end
		end)
	end,
	revert = function(store) for p, o in pairs(store.col or {}) do if p.Parent then p.Color = o end end end })

local function stopEmotes()
	local h = getHum(); if not h then return end
	for _, t in ipairs(h:GetPlayingAnimationTracks()) do if t.Priority == Enum.AnimationPriority.Action then t:Stop() end end
end
GT:AddCommand("emote", { section = P, kind = "action", args = true, usage = "<nombre>", desc = "Emote (wave, point, dance, dance2, dance3, laugh, cheer)",
	apply = function(arg)
		local h = getHum(); if not h then error("sin personaje", 0) end
		arg = trim(arg or ""); if arg == "" then arg = "wave" end
		local ok, res = pcall(function() return h:PlayEmote(arg) end)
		if not (ok and res) then error("emote «" .. arg .. "» no disponible (R15 con emotes habilitados)", 0) end
		return stopEmotes
	end })
GT:AddCommand("dance", { section = P, min = 1, max = 3, default = 1, desc = "Baile 1-3", scope = "char",
	apply = function(v)
		local h = getHum(); if not h then error("sin personaje", 0) end
		local n = ({ "dance", "dance2", "dance3" })[math.floor(v)]
		local ok, res = pcall(function() return h:PlayEmote(n) end)
		if not (ok and res) then error("este juego no permite emotes", 0) end
	end,
	revert = stopEmotes })

GT:Notify("Bloque 2 cargado: movimiento y personaje (35 comandos)", "ok", 3)
end

return GT

]====],
}

POSTS[#POSTS + 1] = {
	Title = "Universal Autofarm", File = "Autofarm.lua", Icon = "🪙", Tag = "Autofarm",
	Description = "Escribe el nombre de un objeto y ve recogiéndolo, con sliders de espera y permanencia.",
	Code = [====[
--// Universal Autofarm (Space Hub)
local LIB_URL = "https://raw.githubusercontent.com/hernapepellote2011-star/Official-space-hub/refs/heads/main/Space_Hub_Library_v1.6.0.lua"
local ADMIN_URL = "https://raw.githubusercontent.com/dream14696/Administrador-de-objetos/refs/heads/main/Official%20script%20admin%20bojects"

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local SpaceHub = loadstring(game:HttpGet(LIB_URL))()

--// Estado
local targetName = ""
local farming = false
local runId = 0
local travelWait = 0.5 -- espera para ir a la siguiente moneda (max 2 s)
local stayTime = 0.2 -- tiempo que permanece en la moneda (max 0.5 s)

--// Si se pega el reporte completo, se queda solo con "Nombre : xxx"
local function parseName(text)
	text = tostring(text or "")
	local n = text:match("Nombre%s*:%s*([^\r\n]+)")
	if n then
		-- pegado en una sola linea: corta donde empieza el siguiente campo
		n = n:gsub("%s+Clase%s*%(tipo%).*$", "")
	else
		n = text:match("^[^\r\n]*") or text
	end
	return (n:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function getRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart"), char
end

local function findTargets(name, root, char)
	local lname = name:lower()
	local out = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name:lower() == lname and not (char and d:IsDescendantOf(char)) then
			local part
			if d:IsA("BasePart") then
				part = d
			elseif d:IsA("Model") then
				part = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true)
			end
			if part then
				table.insert(out, part)
			end
		end
	end
	local origin = root.Position
	table.sort(out, function(a, b)
		return (a.Position - origin).Magnitude < (b.Position - origin).Magnitude
	end)
	return out
end

local function notify(title, content)
	pcall(function()
		SpaceHub:Notify({ Title = title, Content = content, Duration = 3 })
	end)
end

local function startFarm()
	runId += 1
	local my = runId
	task.spawn(function()
		local warnedEmpty, warnedName = false, false
		while farming and my == runId do
			local root, char = getRoot()
			if not root then
				task.wait(0.5)
			elseif targetName == "" then
				if not warnedName then
					warnedName = true
					notify("Autofarm", "Escribe primero el nombre del objeto.")
				end
				task.wait(1)
			else
				warnedName = false
				local list = findTargets(targetName, root, char)
				if #list == 0 then
					if not warnedEmpty then
						warnedEmpty = true
						notify("Autofarm", 'No se encontro "' .. targetName .. '". Reintentando...')
					end
					task.wait(1)
				else
					warnedEmpty = false
					for _, part in ipairs(list) do
						if not (farming and my == runId) then
							break
						end
						root, char = getRoot()
						if not root then
							break
						end
						if part.Parent then
							-- solo mueve al personaje; la camara no se toca
							root.CFrame = CFrame.new(part.Position)
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
							task.wait(stayTime)
							task.wait(travelWait)
						end
					end
				end
			end
		end
	end)
end

--// Menu
local Window = SpaceHub:CreateWindow({ Name = "Universal Autofarm" })
local Tab = Window:CreateTab("Autofarm")

Tab:CreateSection("Objeto a perseguir")

local input
input = Tab:CreateInput({
	Name = "Nombre del objeto",
	PlaceholderText = "Ej: Point",
	CurrentValue = "",
	Callback = function(text)
		local clean = parseName(text)
		targetName = clean
		if clean ~= text then
			input:Set(clean) -- muestra solo el nombre limpio
		end
	end,
})

--// Texto de ayuda + enlace subrayado azul
do
	local box = Instance.new("Frame")
	box.LayoutOrder = Tab._nextOrder and Tab._nextOrder() or 999
	box.Size = UDim2.new(1, 0, 0, 0)
	box.AutomaticSize = Enum.AutomaticSize.Y
	box.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
	box.BorderSizePixel = 0
	box.Parent = Tab.Page
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
	local padding = Instance.new("UIPadding", box)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	local layout = Instance.new("UIListLayout", box)
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	local text = Instance.new("TextLabel")
	text.LayoutOrder = 1
	text.Size = UDim2.new(1, 0, 0, 0)
	text.AutomaticSize = Enum.AutomaticSize.Y
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.Gotham
	text.TextSize = 12
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextColor3 = Color3.fromRGB(170, 175, 190)
	text.Text = "Necesitas ayuda para saber como administrar los datos del nombre del objeto? Carga:"
	text.Parent = box

	local link = Instance.new("TextButton")
	link.LayoutOrder = 2
	link.Size = UDim2.fromOffset(0, 18)
	link.AutomaticSize = Enum.AutomaticSize.X
	link.BackgroundTransparency = 1
	link.AutoButtonColor = false
	link.RichText = true
	link.Font = Enum.Font.GothamMedium
	link.TextSize = 13
	link.TextColor3 = Color3.fromRGB(77, 163, 255)
	link.Text = "<u>Admin Objects</u>"
	link.Parent = box
	link.Activated:Connect(function()
		task.spawn(function()
			local ok, err = pcall(function()
				loadstring(game:HttpGet(ADMIN_URL))()
			end)
			if not ok then
				notify("Admin Objects", "Error al cargar: " .. tostring(err))
			end
		end)
	end)
end

Tab:CreateSection("Autofarm")

Tab:CreateToggle({
	Name = "Activar autofarm",
	CurrentValue = false,
	Callback = function(on)
		farming = on
		if on then
			startFarm()
		else
			runId += 1
		end
	end,
})

Tab:CreateSlider({
	Name = "Espera para ir a la otra moneda",
	Range = { 0, 2 },
	Increment = 0.05,
	Suffix = "s",
	CurrentValue = travelWait,
	Callback = function(v)
		travelWait = v
	end,
})

Tab:CreateSlider({
	Name = "Tiempo en la moneda",
	Range = { 0, 0.5 },
	Increment = 0.05,
	Suffix = "s",
	CurrentValue = stayTime,
	Callback = function(v)
		stayTime = v
	end,
})

]====],
}

POSTS[#POSTS + 1] = {
	Title = "Space Boost FPS", File = "SpaceBoost.lua", Icon = "⚡", Tag = "Rendimiento",
	Description = "Sube los FPS quitando texturas y efectos. Todo se puede restaurar.",
	Code = [====[
--[[
  ⚡ SPACE BOOST | FPS Tool para Delta
  - Todo lo que cambia se guarda y es REVERSIBLE (texturas, materiales, efectos).
  - Botón "Restaurar todo" devuelve los gráficos originales.
  - Los cambios se aplican también a objetos nuevos que aparezcan.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local Debris = game:GetService("Debris")
local LP = Players.LocalPlayer
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local NAME = "SpaceBoostFPS"

-- limpiar instancia anterior
local function killOld(parent)
	pcall(function()
		local o = parent and parent:FindFirstChild(NAME)
		if o then o:Destroy() end
	end)
end
if gethui then pcall(function() killOld(gethui()) end) end
killOld(game:GetService("CoreGui"))
killOld(LP:FindFirstChildOfClass("PlayerGui"))

local gui = Instance.new("ScreenGui")
gui.Name = NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
	local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not ok or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
end

local conns = {}
local function track(c) table.insert(conns, c) return c end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end

------------------------------------------------------------------
-- TEMAS
------------------------------------------------------------------
local function mk(bg, panel, row, a1, a2)
	return {BG = bg, Panel = panel, Row = row, Accent = a1, Accent2 = a2,
		Text = Color3.fromRGB(238, 241, 255), Sub = Color3.fromRGB(150, 158, 185)}
end
local C = Color3.fromRGB
local Themes = {
	["Neón"] = mk(C(12,14,24), C(18,21,36), C(27,31,50), C(0,225,255), C(150,90,255)),
	["Carmesí"] = mk(C(20,10,14), C(30,15,20), C(42,21,28), C(255,60,90), C(255,150,60)),
	["Esmeralda"] = mk(C(8,20,16), C(12,30,24), C(18,42,34), C(40,230,140), C(0,190,220)),
	["Violeta"] = mk(C(16,10,28), C(24,15,42), C(34,22,58), C(190,100,255), C(255,100,200)),
	["Ámbar"] = mk(C(22,16,8), C(33,24,12), C(46,34,18), C(255,190,40), C(255,120,40)),
	["Océano"] = mk(C(8,16,30), C(12,24,44), C(18,34,62), C(60,150,255), C(0,230,200)),
	["Sakura"] = mk(C(26,14,22), C(38,20,32), C(52,28,44), C(255,140,190), C(255,200,230)),
	["Medianoche"] = mk(C(10,10,12), C(18,18,22), C(28,28,34), C(235,235,245), C(120,130,160)),
}
local ThemeOrder = {"Neón", "Carmesí", "Esmeralda", "Violeta", "Ámbar", "Océano", "Sakura", "Medianoche"}
local T = Themes["Neón"]
local themed, onTheme = {}, {}
local OFF_COLOR = C(52, 57, 78)

local function bind(obj, prop, key)
	obj[prop] = T[key]
	table.insert(themed, {obj, prop, key})
	return obj
end

------------------------------------------------------------------
-- EFECTOS: DESTELLOS
------------------------------------------------------------------
local sparklesOn = true
local fx = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100, Active = false}, gui)

local function sparkle(origin, count, color)
	if not sparklesOn or not origin or not origin.Parent then return end
	local ap = origin.AbsolutePosition + origin.AbsoluteSize / 2
	for _ = 1, count or 10 do
		local sz = math.random(4, 9)
		local s = new("Frame", {
			Size = UDim2.fromOffset(sz, sz), Rotation = 45, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(ap.X, ap.Y), BorderSizePixel = 0,
			BackgroundColor3 = color or (math.random() > 0.5 and T.Accent or T.Accent2),
		}, fx)
		local ang = math.random() * math.pi * 2
		local dist = math.random(18, 55)
		local tw = TweenService:Create(s, TweenInfo.new(0.55 + math.random() * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(ap.X + math.cos(ang) * dist, ap.Y + math.sin(ang) * dist),
			Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Rotation = 225,
		})
		tw:Play()
		Debris:AddItem(s, 1)
	end
end

------------------------------------------------------------------
-- VENTANA PRINCIPAL
------------------------------------------------------------------
local WIN_W, WIN_H = 520, 330
local main = bind(new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(WIN_W, WIN_H), BorderSizePixel = 0,
}, gui), "BackgroundColor3", "BG")
corner(main, 14)
local uiscale = new("UIScale", {Scale = 0.85}, main)
local baseScale = 1
do
	local cam = workspace.CurrentCamera
	if cam then
		local vp = cam.ViewportSize
		baseScale = math.clamp(math.min((vp.X - 16) / WIN_W, (vp.Y - 16) / WIN_H), 0.5, 1)
	end
end

local stroke = new("UIStroke", {Thickness = 2, Color = Color3.new(1, 1, 1)}, main)
local grad = new("UIGradient", {}, stroke)
local function refreshGrad()
	grad.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, T.Accent), ColorSequenceKeypoint.new(0.5, T.Accent2), ColorSequenceKeypoint.new(1, T.Accent)}
end
refreshGrad()
table.insert(onTheme, refreshGrad)
track(RunService.Heartbeat:Connect(function(dt) grad.Rotation = (grad.Rotation + dt * 60) % 360 end))

-- barra superior
local top = new("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Active = true}, main)
bind(new("TextLabel", {
	BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(190, 40),
	Text = "⚡ SPACE BOOST  FPS Tool", Font = Enum.Font.GothamBlack, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
}, top), "TextColor3", "Accent")
local statsLbl = bind(new("TextLabel", {
	BackgroundTransparency = 1, Position = UDim2.fromOffset(205, 0), Size = UDim2.fromOffset(215, 40),
	Text = "FPS --", Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right,
}, top), "TextColor3", "Sub")

local function topBtn(txt, x)
	local b = bind(new("TextButton", {
		Size = UDim2.fromOffset(28, 26), Position = UDim2.new(1, x, 0, 7), Text = txt,
		Font = Enum.Font.GothamBold, TextSize = 16, BorderSizePixel = 0,
	}, top), "BackgroundColor3", "Row")
	bind(b, "TextColor3", "Text")
	corner(b, 8)
	return b
end
local minBtn = topBtn("–", -70)
local closeBtn = topBtn("×", -38)

-- sidebar y contenido
local side = bind(new("Frame", {Position = UDim2.fromOffset(8, 44), Size = UDim2.fromOffset(112, WIN_H - 52), BorderSizePixel = 0}, main), "BackgroundColor3", "Panel")
corner(side, 10)
new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, side)
new("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, side)

local content = bind(new("Frame", {Position = UDim2.fromOffset(128, 44), Size = UDim2.fromOffset(WIN_W - 136, WIN_H - 52), BorderSizePixel = 0}, main), "BackgroundColor3", "Panel")
corner(content, 10)
local holder = new("Frame", {Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundTransparency = 1}, content)

------------------------------------------------------------------
-- DRAG
------------------------------------------------------------------
local function makeDraggable(handle, target)
	local dragging, start, startPos, moved = false, nil, nil, false
	handle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging, moved, start, startPos = true, false, inp.Position, target.Position
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	track(UIS.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - start
			if d.Magnitude > 6 then moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	return function() return moved end
end
makeDraggable(top, main)

------------------------------------------------------------------
-- NOTIFICACIONES Y DIÁLOGO DE ADVERTENCIA
------------------------------------------------------------------
local function notify(text)
	local f = bind(new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(300, 28),
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, BorderSizePixel = 0, ZIndex = 70,
	}, main), "BackgroundColor3", "Row")
	bind(f, "TextColor3", "Text")
	corner(f, 8)
	new("UIStroke", {Color = T.Accent, Thickness = 1, Transparency = 0.4}, f)
	task.delay(2.4, function()
		if f.Parent then
			TweenService:Create(f, TweenInfo.new(0.4), {BackgroundTransparency = 1, TextTransparency = 1}):Play()
			Debris:AddItem(f, 0.5)
		end
	end)
end

local function confirm(title, text, okT, noT, okCb, noCb)
	local shade = new("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4,
		Text = "", AutoButtonColor = false, ZIndex = 60,
	}, main)
	corner(shade, 14)
	local box = bind(new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(330, 170),
		BorderSizePixel = 0, ZIndex = 61,
	}, shade), "BackgroundColor3", "Panel")
	corner(box, 12)
	new("UIStroke", {Color = C(255, 170, 40), Thickness = 2}, box)
	new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 26),
		Text = title, Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = C(255, 190, 60),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 62}, box)
	bind(new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 38), Size = UDim2.new(1, -28, 0, 80),
		Text = text, Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 62}, box), "TextColor3", "Text")
	local function close() if shade.Parent then shade:Destroy() end end
	local function btn(txt, x, w, accent, cb)
		local b = new("TextButton", {Position = UDim2.new(x, 0, 1, -42), Size = UDim2.new(w, -6, 0, 32), Text = txt,
			Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0, ZIndex = 62, TextWrapped = true,
			BackgroundColor3 = accent and T.Accent or T.Row, TextColor3 = accent and C(10, 10, 16) or T.Text}, box)
		corner(b, 8)
		b.MouseButton1Click:Connect(function() close() if cb then cb() end end)
	end
	box.Size = UDim2.fromOffset(330, 170)
	btn(okT or "Aceptar", 0.02, 0.48, true, okCb)
	btn(noT or "Cancelar", 0.5, 0.48, false, noCb)
	shade.MouseButton1Click:Connect(close)
end

------------------------------------------------------------------
-- PESTAÑAS
------------------------------------------------------------------
local pages, tabBtns, curTab = {}, {}, nil
local function selectTab(name)
	curTab = name
	for n, p in pairs(pages) do p.Visible = (n == name) end
	for n, b in pairs(tabBtns) do
		local sel = (n == name)
		TweenService:Create(b, TweenInfo.new(0.25), {
			BackgroundColor3 = sel and T.Accent or T.Row,
			TextColor3 = sel and C(10, 10, 16) or T.Text,
		}):Play()
	end
end
table.insert(onTheme, function() if curTab then selectTab(curTab) end end)

local function addTab(name, order)
	local b = new("TextButton", {Size = UDim2.new(1, 0, 0, 34), Text = name, Font = Enum.Font.GothamBold, TextSize = 12,
		BorderSizePixel = 0, LayoutOrder = order, BackgroundColor3 = T.Row, TextColor3 = T.Text}, side)
	corner(b, 8)
	local p = new("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false}, holder)
	bind(p, "ScrollBarImageColor3", "Accent")
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, p)
	new("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, p)
	pages[name], tabBtns[name] = p, b
	b.MouseButton1Click:Connect(function() selectTab(name) sparkle(b, 6) end)
	return p
end

local function addHeader(page, text)
	local l = bind(new("TextLabel", {Size = UDim2.new(1, -4, 0, 20), BackgroundTransparency = 1, Text = "  " .. text,
		Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, page), "TextColor3", "Accent2")
	return l
end

local function mkRow(page, name, desc)
	local row = bind(new("Frame", {Size = UDim2.new(1, -4, 0, 52), BorderSizePixel = 0}, page), "BackgroundColor3", "Row")
	corner(row, 10)
	bind(new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -112, 0, 18),
		Text = name, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, row), "TextColor3", "Text")
	bind(new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -112, 0, 24),
		Text = desc or "", Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top}, row), "TextColor3", "Sub")
	return row
end

local function addButton(page, name, desc, btnText, cb)
	local row = mkRow(page, name, desc)
	local b = bind(new("TextButton", {Size = UDim2.fromOffset(92, 28), Position = UDim2.new(1, -102, 0.5, -14), Text = btnText,
		Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0, TextColor3 = C(10, 10, 16), TextWrapped = true}, row), "BackgroundColor3", "Accent")
	corner(b, 8)
	b.MouseButton1Click:Connect(function() sparkle(b, 8) cb(b) end)
	return b
end

------------------------------------------------------------------
-- MOTOR DE FEATURES (todo reversible)
------------------------------------------------------------------
local Features, FeatureList = {}, {}
local setFeature

local function addToggle(page, id, name, desc, warn, impl)
	local F = {id = id, state = false, warn = warn, impl = impl}
	Features[id] = F
	table.insert(FeatureList, F)
	local row = mkRow(page, name .. (warn and "  ⚠" or ""), desc)
	local track_ = new("Frame", {Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -58, 0.5, -12), BorderSizePixel = 0, BackgroundColor3 = OFF_COLOR}, row)
	corner(track_, 12)
	local knob = new("Frame", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1)}, track_)
	corner(knob, 9)
	local glow = new("UIStroke", {Thickness = 0, Color = T.Accent, Transparency = 0.2}, track_)
	function F.ui(v, silent)
		TweenService:Create(knob, TweenInfo.new(0.22, Enum.EasingStyle.Back), {Position = v and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)}):Play()
		TweenService:Create(track_, TweenInfo.new(0.25), {BackgroundColor3 = v and T.Accent or OFF_COLOR}):Play()
		TweenService:Create(glow, TweenInfo.new(0.25), {Thickness = v and 3 or 0}):Play()
		if not silent then sparkle(track_, v and 14 or 5, v and nil or C(150, 155, 180)) end
	end
	table.insert(onTheme, function()
		glow.Color = T.Accent
		if F.state then track_.BackgroundColor3 = T.Accent end
	end)
	local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5}, row)
	btn.MouseButton1Click:Connect(function()
		if F.state then
			setFeature(id, false)
		elseif warn then
			confirm("⚠ Advertencia", warn, "Activar", "Cancelar", function() setFeature(id, true) end)
		else
			setFeature(id, true)
		end
	end)
	return F
end

function setFeature(id, v, silent)
	local F = Features[id]
	if not F or F.state == v then return end
	F.state = v
	F.ui(v, silent)
	local ok = pcall(v and F.impl.on or F.impl.off)
	if not ok then notify("No se pudo aplicar: " .. id) end
end

-- features por instancias (guardan valor original en memoria)
local IDefs = {}
local function applyTo(d, inst)
	local ok, pass = pcall(d.test, inst)
	if ok and pass and d.store[inst] == nil then
		local ok2, cur = pcall(function() return inst[d.prop] end)
		if ok2 then
			d.store[inst] = cur
			pcall(function() inst[d.prop] = d.value end)
		end
	end
end
local function instFeature(specs)
	local defs = {}
	for _, s in ipairs(specs) do
		local d = {test = s[1], prop = s[2], value = s[3], store = setmetatable({}, {__mode = "k"}), active = false}
		table.insert(defs, d)
		table.insert(IDefs, d)
	end
	return {
		on = function()
			for _, d in ipairs(defs) do d.active = true end
			local n = 0
			for _, root in ipairs({workspace, Lighting}) do
				for _, i in ipairs(root:GetDescendants()) do
					if not defs[1].active then return end
					for _, d in ipairs(defs) do applyTo(d, i) end
					n += 1
					if n % 600 == 0 then task.wait() end
				end
			end
		end,
		off = function()
			for _, d in ipairs(defs) do
				d.active = false
				for i, v in pairs(d.store) do
					pcall(function() i[d.prop] = v end)
					d.store[i] = nil
				end
			end
		end,
	}
end
local function onAdded(i)
	for _, d in ipairs(IDefs) do
		if d.active then applyTo(d, i) end
	end
end
track(workspace.DescendantAdded:Connect(onAdded))
track(Lighting.DescendantAdded:Connect(onAdded))

-- features por propiedades de un objeto
local function propsFeature(getObj, map)
	local orig = {}
	return {
		on = function()
			local obj = getObj()
			if not obj then return end
			for k, v in pairs(map) do
				pcall(function() orig[k] = obj[k] obj[k] = v end)
			end
		end,
		off = function()
			local obj = getObj()
			if not obj then return end
			for k, v in pairs(orig) do pcall(function() obj[k] = v end) end
			orig = {}
		end,
	}
end
local function combine(a, b)
	return {on = function() a.on() b.on() end, off = function() a.off() b.off() end}
end
local function hiddenFeature(getObj, prop, value)
	local orig
	return {
		on = function()
			local obj = getObj()
			if not obj then return end
			local ok, v = pcall(function() return gethiddenproperty(obj, prop) end)
			if ok then orig = v pcall(function() sethiddenproperty(obj, prop, value) end)
			else pcall(function() orig = obj[prop] obj[prop] = value end) end
		end,
		off = function()
			local obj = getObj()
			if not obj or orig == nil then return end
			if not pcall(function() sethiddenproperty(obj, prop, orig) end) then pcall(function() obj[prop] = orig end) end
			orig = nil
		end,
	}
end

local function isPart(i) return i:IsA("BasePart") and not i:IsA("Terrain") end
local function ownerOf(i)
	local m = i:FindFirstAncestorOfClass("Model")
	while m do
		local p = Players:GetPlayerFromCharacter(m)
		if p then return p end
		m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
	end
end
local function isOther(i) local o = ownerOf(i) return o ~= nil and o ~= LP end

local getLighting = function() return Lighting end
local getTerrain = function() return Terrain end

------------------------------------------------------------------
-- DEFINICIÓN DE IMPLEMENTACIONES
------------------------------------------------------------------
local qOrig, mOrig
local IMPL = {
	quality = {
		on = function()
			qOrig = settings().Rendering.QualityLevel
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			pcall(function()
				mOrig = settings().Rendering.MeshPartDetailLevel
				settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
			end)
		end,
		off = function()
			if qOrig then settings().Rendering.QualityLevel = qOrig end
			if mOrig then pcall(function() settings().Rendering.MeshPartDetailLevel = mOrig end) end
		end,
	},
	shadows = combine(
		propsFeature(getLighting, {GlobalShadows = false, ShadowSoftness = 0}),
		instFeature({{function(i) return isPart(i) and i.CastShadow end, "CastShadow", false}})
	),
	simplelight = propsFeature(getLighting, {EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0, Brightness = 2}),
	tech = hiddenFeature(getLighting, "Technology", Enum.Technology.Compatibility),
	reflect = instFeature({{function(i) return isPart(i) and i.Reflectance > 0 end, "Reflectance", 0}}),
	materials = instFeature({{function(i) return isPart(i) and i.Material ~= Enum.Material.SmoothPlastic end, "Material", Enum.Material.SmoothPlastic}}),
	water = propsFeature(getTerrain, {WaterWaveSize = 0, WaterWaveSpeed = 0, WaterReflectance = 0}),
	grass = hiddenFeature(getTerrain, "Decoration", false),
	atmo = instFeature({
		{function(i) return i:IsA("Atmosphere") and i.Density > 0 end, "Density", 0},
		{function(i) return i:IsA("Atmosphere") and i.Haze > 0 end, "Haze", 0},
	}),
	clouds = instFeature({{function(i) return i:IsA("Clouds") and i.Enabled end, "Enabled", false}}),
	post = instFeature({{function(i) return i:IsA("PostEffect") and i.Enabled end, "Enabled", false}}),
	particles = instFeature({{function(i)
		return (i:IsA("ParticleEmitter") or i:IsA("Trail") or i:IsA("Beam") or i:IsA("Fire") or i:IsA("Smoke") or i:IsA("Sparkles")) and i.Enabled
	end, "Enabled", false}}),
	lights = instFeature({{function(i) return i:IsA("Light") and i.Enabled end, "Enabled", false}}),
	sounds = instFeature({{function(i) return i:IsA("Sound") and i.Volume > 0 end, "Volume", 0}}),
	hideplayers = instFeature({
		{function(i) return isPart(i) and i.Transparency < 1 and isOther(i) end, "Transparency", 1},
		{function(i) return i:IsA("Decal") and i.Transparency < 1 and isOther(i) end, "Transparency", 1},
	}),
	accessories = instFeature({{function(i)
		return i.Name == "Handle" and isPart(i) and i.Transparency < 1 and i.Parent and i.Parent:IsA("Accessory") and isOther(i)
	end, "Transparency", 1}}),
	textures = instFeature({{function(i) return i:IsA("Decal") and i.Transparency < 1 end, "Transparency", 1}}),
	meshtex = instFeature({
		{function(i) return i:IsA("MeshPart") and i.TextureID ~= "" end, "TextureID", ""},
		{function(i) return i:IsA("SpecialMesh") and i.TextureId ~= "" end, "TextureId", ""},
	}),
	render3d = {
		on = function() RunService:Set3dRenderingEnabled(false) end,
		off = function() RunService:Set3dRenderingEnabled(true) end,
	},
	autoclean = {
		on = function()
			task.spawn(function()
				while Features.autoclean.state and gui.Parent do
					collectgarbage("collect")
					for _ = 1, 60 do
						if not Features.autoclean.state then return end
						task.wait(1)
					end
				end
			end)
		end,
		off = function() end,
	},
	hud = {on = function() end, off = function() end}, -- se enlaza abajo
	sparkles = {on = function() sparklesOn = true end, off = function() sparklesOn = false end},
}

------------------------------------------------------------------
-- PÁGINAS
------------------------------------------------------------------
local pQuick = addTab("⚡ Rápido", 1)
local pGfx = addTab("🖼 Gráficos", 2)
local pFx = addTab("✨ Efectos", 3)
local pTex = addTab("🧱 Texturas", 4)
local pClean = addTab("🧹 Limpieza", 5)
local pTheme = addTab("🎨 Temas", 6)

-- ===== Rápido =====
local PRESETS = {
	eq = {"shadows", "post", "particles", "reflect", "clouds", "water", "simplelight"},
}
PRESETS.max = {table.unpack(PRESETS.eq)}
for _, k in ipairs({"atmo", "quality", "lights", "grass", "accessories", "materials"}) do table.insert(PRESETS.max, k) end
PRESETS.potato = {table.unpack(PRESETS.max)}
for _, k in ipairs({"textures", "meshtex", "hideplayers"}) do table.insert(PRESETS.potato, k) end

local function runPreset(list)
	task.spawn(function()
		for _, id in ipairs(list) do setFeature(id, true, true) end
		notify("Preset aplicado ✔  (reversible)")
	end)
end

local capIdx = 0
local caps = {{"Sin límite", 0}, {"30", 30}, {"45", 45}, {"60", 60}, {"90", 90}, {"120", 120}, {"144", 144}, {"240", 240}}

local function restoreAll()
	for _, F in ipairs(FeatureList) do
		if F.state and F.id ~= "sparkles" and F.id ~= "hud" then setFeature(F.id, false, true) end
	end
	if capIdx > 0 and setfpscap then pcall(setfpscap, 60) end
	capIdx = 0
end

addHeader(pQuick, "PRESETS (todo reversible)")
addButton(pQuick, "Equilibrado", "Sombras, post-proceso, partículas, agua y reflejos.", "Aplicar", function() runPreset(PRESETS.eq) end)
addButton(pQuick, "Máximo FPS  ⚠", "Equilibrado + calidad mínima, luces, materiales planos, pasto.", "Aplicar", function()
	confirm("⚠ Máximo FPS", "Se cambiarán materiales y calidad gráfica. Es reversible con 'Restaurar todo'. ¿Continuar?", "Aplicar", "Cancelar", function() runPreset(PRESETS.max) end)
end)
addButton(pQuick, "Modo patata  ⚠⚠", "TODO: sin texturas, sin decals, sin jugadores ajenos. Se ve muy feo.", "Aplicar", function()
	confirm("⚠ Modo patata", "Se ocultarán TEXTURAS, decals, texturas de mallas y jugadores ajenos. Nada se elimina: puedes revertir con 'Restaurar todo'.", "Entendido, aplicar", "Cancelar", function() runPreset(PRESETS.potato) end)
end)
addButton(pQuick, "Restaurar todo", "Devuelve gráficos, texturas, materiales y efectos originales.", "Restaurar", function()
	confirm("Restaurar gráficos", "Se revertirán TODAS las opciones activadas.", "Restaurar", "Cancelar", function()
		restoreAll() notify("Gráficos restaurados ✔")
	end)
end)
addHeader(pQuick, "RENDIMIENTO")
local capBtn
capBtn = addButton(pQuick, "Límite de FPS", "Toca para cambiar el tope de FPS.", "Sin cambios", function(b)
	if not setfpscap then notify("Tu executor no soporta setfpscap") return end
	capIdx = capIdx % #caps + 1
	pcall(setfpscap, caps[capIdx][2])
	b.Text = caps[capIdx][1] == "Sin límite" and "Sin límite" or (caps[capIdx][1] .. " FPS")
end)
addToggle(pQuick, "hud", "HUD flotante de FPS", "Muestra FPS/ping/RAM en pantalla.", nil, IMPL.hud)
addToggle(pQuick, "render3d", "Modo ahorro (apagar 3D)", "Pantalla negra: ideal para AFK/farmeo.",
	"Se apagará el renderizado 3D (pantalla negra). La interfaz seguirá visible. Desactívalo para volver a ver.", IMPL.render3d)

-- ===== Gráficos =====
addHeader(pGfx, "CALIDAD E ILUMINACIÓN")
addToggle(pGfx, "quality", "Calidad gráfica mínima", "QualityLevel 1 + mallas en baja calidad.", nil, IMPL.quality)
addToggle(pGfx, "shadows", "Sin sombras", "Apaga sombras globales y de partes.", nil, IMPL.shadows)
addToggle(pGfx, "simplelight", "Iluminación simple", "Quita brillos ambientales y especulares.", nil, IMPL.simplelight)
addToggle(pGfx, "tech", "Iluminación compatibilidad", "Experimental: puede requerir reentrar al juego.", nil, IMPL.tech)
addHeader(pGfx, "MUNDO")
addToggle(pGfx, "water", "Agua plana", "Sin olas ni reflejos en el agua.", nil, IMPL.water)
addToggle(pGfx, "grass", "Sin pasto 3D", "Quita la decoración del terreno.", nil, IMPL.grass)
addToggle(pGfx, "atmo", "Sin atmósfera/niebla", "Densidad y bruma a cero.", nil, IMPL.atmo)
addToggle(pGfx, "clouds", "Sin nubes", "Oculta nubes volumétricas.", nil, IMPL.clouds)
addToggle(pGfx, "reflect", "Sin reflejos", "Reflectance de partes a 0.", nil, IMPL.reflect)

-- ===== Efectos =====
addHeader(pFx, "EFECTOS VISUALES")
addToggle(pFx, "post", "Sin post-proceso", "Bloom, blur, rayos de sol, color, profundidad.", nil, IMPL.post)
addToggle(pFx, "particles", "Sin partículas", "Humo, fuego, destellos, trails y beams.", nil, IMPL.particles)
addToggle(pFx, "lights", "Sin luces dinámicas", "Apaga PointLight, SpotLight y SurfaceLight.", nil, IMPL.lights)
addHeader(pFx, "JUGADORES Y SONIDO")
addToggle(pFx, "accessories", "Ocultar accesorios ajenos", "Gorros, alas y accesorios de otros.", nil, IMPL.accessories)
addToggle(pFx, "hideplayers", "Ocultar jugadores ajenos", "Gran mejora de FPS en servidores llenos.", nil, IMPL.hideplayers)
addToggle(pFx, "sounds", "Silenciar sonidos del mundo", "Volumen 0 en sonidos del juego.", nil, IMPL.sounds)

-- ===== Texturas =====
addHeader(pTex, "TEXTURAS (NO se eliminan, se restauran)")
addToggle(pTex, "materials", "Materiales planos", "Todo en SmoothPlastic.",
	"Todas las partes cambiarán a plástico liso. Es reversible: el material original se guarda y se restaura al apagar.", IMPL.materials)
addToggle(pTex, "textures", "Ocultar decals y texturas", "Decal/Texture a transparencia total.",
	"Se ocultarán decals y texturas del mapa (se verá plano). No se borran: al apagar vuelven.", IMPL.textures)
addToggle(pTex, "meshtex", "Quitar texturas de mallas", "Mallas sin textura (reversible).",
	"Las mallas perderán su textura visual. La textura original se guarda en memoria y se restaura al apagar. No cierres el menú sin restaurar.", IMPL.meshtex)

-- ===== Limpieza =====
addHeader(pClean, "MEMORIA Y CACHÉ")
addButton(pClean, "Liberar memoria (GC)", "Recolecta basura de Lua (3 pasadas).", "Limpiar", function()
	task.spawn(function()
		local before = collectgarbage("count")
		for _ = 1, 3 do collectgarbage("collect") task.wait(0.1) end
		local freed = math.max(0, before - collectgarbage("count")) / 1024
		notify(string.format("Liberado ≈ %.1f MB de memoria Lua", freed))
	end)
end)
addButton(pClean, "Borrar efectos temporales  ⚠", "Elimina explosiones, humo, fuego y chispas sueltas.", "Borrar", function()
	confirm("⚠ Eliminación permanente", "Se ELIMINARÁN explosiones, humo, fuego y chispas del mapa. Esta acción NO es reversible hasta que el juego los recree.", "Eliminar", "Cancelar", function()
		task.spawn(function()
			local n = 0
			for i, inst in ipairs(workspace:GetDescendants()) do
				if inst:IsA("Explosion") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") then
					pcall(function() inst:Destroy() end)
					n += 1
				end
				if i % 800 == 0 then task.wait() end
			end
			collectgarbage("collect")
			notify("Eliminados " .. n .. " efectos temporales")
		end)
	end)
end)
addButton(pClean, "Limpieza total", "GC + efectos temporales + restos.", "Ejecutar", function()
	confirm("⚠ Limpieza total", "Ejecuta GC y borra efectos temporales (no reversible). Las texturas NO se tocan.", "Ejecutar", "Cancelar", function()
		task.spawn(function()
			for _, inst in ipairs(workspace:GetDescendants()) do
				if inst:IsA("Explosion") or inst:IsA("Smoke") or inst:IsA("Fire") or inst:IsA("Sparkles") then pcall(function() inst:Destroy() end) end
			end
			for _ = 1, 3 do collectgarbage("collect") task.wait(0.1) end
			notify("Limpieza total completada ✔")
		end)
	end)
end)
addToggle(pClean, "autoclean", "Auto-limpieza cada 60 s", "Libera memoria automáticamente.", nil, IMPL.autoclean)

-- ===== Temas =====
addHeader(pTheme, "ESTILO")
addToggle(pTheme, "sparkles", "Destellos", "Efectos de chispas al activar opciones.", nil, IMPL.sparkles)
addHeader(pTheme, "TEMAS")

local function setTheme(name)
	T = Themes[name]
	for i = #themed, 1, -1 do
		local t = themed[i]
		if not t[1]:IsDescendantOf(game) then
			table.remove(themed, i)
		else
			TweenService:Create(t[1], TweenInfo.new(0.4), {[t[2]] = T[t[3]]}):Play()
		end
	end
	for _, f in ipairs(onTheme) do pcall(f) end
	sparkle(main, 18)
end
for _, n in ipairs(ThemeOrder) do
	addButton(pTheme, n, "Aplicar este tema.", "Usar", function() setTheme(n) end)
end

-- activar destellos por defecto
setFeature("sparkles", true, true)

------------------------------------------------------------------
-- HUD FLOTANTE + CONTADOR
------------------------------------------------------------------
local hudF = bind(new("Frame", {Position = UDim2.new(0, 12, 0, 60), Size = UDim2.fromOffset(150, 26), BorderSizePixel = 0, Visible = false, Active = true}, gui), "BackgroundColor3", "BG")
corner(hudF, 8)
new("UIStroke", {Color = T.Accent, Thickness = 1.5, Transparency = 0.3}, hudF)
local hudL = bind(new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "FPS --", Font = Enum.Font.GothamBold, TextSize = 12}, hudF), "TextColor3", "Accent")
makeDraggable(hudF, hudF)
IMPL.hud.on = function() hudF.Visible = true end
IMPL.hud.off = function() hudF.Visible = false end

local frames, acc = 0, 0
track(RunService.Heartbeat:Connect(function(dt)
	frames += 1
	acc += dt
	if acc >= 0.5 then
		local fps = math.floor(frames / acc + 0.5)
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		local ram = 0
		pcall(function() ram = math.floor(Stats:GetTotalMemoryUsageMb()) end)
		statsLbl.Text = string.format("FPS %d  •  %dms  •  %dMB", fps, ping, ram)
		hudL.Text = string.format("FPS %d | %dms | %dMB", fps, ping, ram)
		frames, acc = 0, 0
	end
end))

------------------------------------------------------------------
-- MINIMIZAR / CERRAR
------------------------------------------------------------------
local bubble = bind(new("TextButton", {
	Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 16, 0.5, 0), Text = "⚡", TextSize = 22,
	Font = Enum.Font.GothamBlack, BorderSizePixel = 0, Visible = false,
}, gui), "BackgroundColor3", "BG")
bind(bubble, "TextColor3", "Accent")
corner(bubble, 23)
new("UIStroke", {Color = T.Accent, Thickness = 2}, bubble)
local bubbleMoved = makeDraggable(bubble, bubble)

local function showMain()
	main.Visible = true
	bubble.Visible = false
	uiscale.Scale = baseScale * 0.85
	TweenService:Create(uiscale, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = baseScale}):Play()
end
minBtn.MouseButton1Click:Connect(function()
	TweenService:Create(uiscale, TweenInfo.new(0.2), {Scale = 0.01}):Play()
	task.delay(0.2, function() main.Visible = false bubble.Visible = true sparkle(bubble, 8) end)
end)
bubble.MouseButton1Click:Connect(function() if not bubbleMoved() then showMain() end end)

closeBtn.MouseButton1Click:Connect(function()
	confirm("Cerrar menú", "¿Quieres restaurar los gráficos antes de cerrar? Si cierras sin restaurar, los cambios (texturas ocultas, etc.) se mantienen.",
		"Restaurar y cerrar", "Cerrar sin restaurar",
		function() restoreAll() gui:Destroy() end,
		function() gui:Destroy() end)
end)

gui.Destroying:Connect(function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end)

selectTab("⚡ Rápido")
showMain()
task.delay(0.5, function() notify("Space Boost listo ⚡") sparkle(main, 22) end)

]====],
}

--// Ventana
Window = SpaceHub:CreateWindow({
	Name = "Space Loader",
	LoadingDuration = 1.5,
	ToggleKey = Enum.KeyCode.RightControl,
})

-- Se renombra para que un script que también use Space Hub (ej. Autofarm) no cierre el loader
local lugares = { game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui") }
pcall(function() table.insert(lugares, game:GetService("CoreGui")) end)
for _, lugar in pairs(lugares) do
	pcall(function()
		local g = lugar:FindFirstChild("SpaceHubMenu")
		if g then
			local viejo = lugar:FindFirstChild("SpaceHubLoader")
			if viejo then viejo:Destroy() end
			g.Name = "SpaceHubLoader"
		end
	end)
end

local Feed = Window:CreateTab("Publicaciones")
Feed:CreateSection("Publicaciones · " .. #POSTS)
for _, p in ipairs(POSTS) do
	Feed:CreatePost(p)
end
