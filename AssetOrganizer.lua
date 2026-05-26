local folder = workspace["KayKit_ResourceBits0"]   -- <- измени при необходимости
local basePad = 2        -- минимальный отступ между маленькими объектами
local scale   = 0.5      -- коэффициент увеличения отступа от размеров
local rawLength = 200    -- Default 200

-- собрать и отсортировать модели
local models = {}
for _,obj in ipairs(folder:GetChildren()) do
	if obj:IsA("Model") then table.insert(models, obj) end
end
table.sort(models, function(a,b) return a.Name:lower() < b.Name:lower() end)
if #models == 0 then return end

-- подготовка переменных размещения
local origin = Vector3.new(0,0,0)   -- начало сетки
local curX, curZ = 0, 0
local rowHeight = 0                -- высота текущей строки (по Z)

for i,mdl in ipairs(models) do
	-- размер модели
	local _,size = mdl:GetBoundingBox()

	-- если объект не помещается в текущий ряд → начинаем новую строку
	if i > 1 then
		-- проверяем, поместится ли в текущий ряд (пример: 100‑сторонний лимит)
		if curX + size.X > rawLength then
			curX = 0
			curZ = curZ + rowHeight + basePad
			rowHeight = 0
		end
	end

	-- позиция с учётом динамического отступа
	local target = origin + Vector3.new(
		curX + size.X/2,
		0,
		curZ + size.Z/2
	)
	mdl:MoveTo(target)

	-- обновляем координаты для следующего объекта
	curX = curX + size.X + basePad + size.X*scale   -- расстояние до следующего по X
	rowHeight = math.max(rowHeight, size.Z + basePad + size.Z*scale) -- высота строки
end
