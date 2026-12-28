class_name DB
extends RefCounted
## Вся игровая база данных: подклассы, оружие, снаряжение, усиления, заклинания, враги
const STAT := {
	"dmg": ["Сила атаки", "%"], "aspd": ["Скорость атаки", "%"], "area": ["Радиус атаки", "%"], "move": ["Скорость бега", "%"], "hp": ["Здоровье", ""], "crit": ["Шанс крита", "%"], "critd": ["Урон крита", "%"],
	"armor": ["Защита", "%"], "steal": ["Вампиризм", "%"], "regen": ["Регенерация", "/с"], "stam": ["Выносливость", ""], "coin": ["Добыча монет", "%"], "xp": ["Опыт", "%"], "cdr": ["Перезарядка умений", "%"], "luck": ["Удача", "%"],
	"dash": ["Рывков подряд", ""], "pierce": ["Пробивание", ""], "summon": ["Сила призванных", "%"], "spell": ["Сила умений", "%"], "flask": ["Глотков фляги", ""], "parry": ["Окно парирования", "%"],
	"e_bleed": ["Кровотечение", "%"], "e_dark": ["Тьма", "%"], "e_ice": ["Лёд", "%"], "e_lightning": ["Молния", "%"], "e_fire": ["Огонь", "%"], "e_poison": ["Яд", "%"], "e_rot": ["Гниль", "%"],
}
const EFFECTS := ["bleed", "dark", "ice", "lightning", "fire", "poison", "rot"]
const ECOL := {"bleed": Color(0.85,0.06,0.08), "dark": Color(0.45,0.15,0.9), "ice": Color(0.45,0.85,1.0), "lightning": Color(1.0,0.9,0.35), "fire": Color(1.0,0.42,0.08), "poison": Color(0.45,0.9,0.2), "rot": Color(0.85,0.3,0.25)}
const RAR := ["Обычное", "Редкое", "Эпическое", "Легендарное"]
const RCOL := [Color("b8b0a0"), Color("6fa8dc"), Color("b080e8"), Color("f0b040")]
const CLASSES := {"range": "Дальний бой", "melee": "Ближний бой", "mage": "Маг"}
## unlock: [счётчик, сколько, текст]
const SUBS := {
	"archer": {cls="range", name="Лучник", hp=105, stam=100, move=6.3, skill="Ливень стрел", skill_cd=7.0, attack="Прицельный выстрел", passive={"move":12}, ptext="Лёгкая поступь: +12% скорости бега", desc="Держит дистанцию. Стрелы взмывают в небо и обрушиваются на врагов.", unlock=[], idle="bow"},
	"crossbow": {cls="range", name="Арбалетчик", hp=120, stam=95, move=5.8, skill="Залп болтов", skill_cd=6.0, attack="Пробивающий болт", passive={"pierce":3,"critd":20}, ptext="Сквозной болт: пробивает 3 врагов, +20% урона крита", desc="Тяжёлые болты прошивают целый строй.", unlock=["kills_range", 80, "Убить 80 врагов классом «Дальний бой»"], idle="xbow"},
	"dagger": {cls="range", name="Мастер кинжалов", hp=100, stam=120, move=6.5, skill="Веер теней", skill_cd=5.0, attack="Конус кинжалов", passive={"dash":1,"crit":6}, ptext="Танец: +1 рывок подряд, +6% крита", desc="Кинжалы закручиваются в воздухе и сходятся на цели.", unlock=["dodges", 25, "Увернуться от 25 атак"], idle="duald"},
	"great": {cls="melee", name="Двуручный меч", hp=165, stam=105, move=5.4, skill="Вихрь", skill_cd=7.0, attack="Сокрушающий взмах", passive={"armor":12,"area":10}, ptext="Несокрушимый: +12% защиты, +10% радиуса, удар не сбить", desc="Медленные, но чудовищные удары. Вихрь сметает всё вокруг.", unlock=[], idle="great"},
	"dual": {cls="melee", name="Два меча", hp=135, stam=115, move=6.0, skill="Кровавая ярость", skill_cd=9.0, attack="Шквал клинков", passive={"aspd":10}, ptext="Берсерк: до +100% урона при потере здоровья. Парирование вместо уклонения", desc="Чем ближе смерть, тем страшнее удары.", unlock=["lowhp_kills", 30, "Убить 30 врагов при здоровье ниже 40%"], idle="dual", parry=true},
	"katana": {cls="melee", name="Катана", hp=120, stam=110, move=6.2, skill="Иайдо", skill_cd=5.0, attack="Изящный разрез", passive={"e_bleed":25,"crit":5}, ptext="Острота: +25% кровотечения, +5% крита, эффекты сильнее на 25%", desc="Скольжение, разрез, тишина. Мастер эффектов.", unlock=["boss_1", 1, "Победить владыку Павшего города"], idle="katana"},
	"staff": {cls="mage", name="Чародей", hp=100, stam=100, move=5.8, skill="Чародейский залп", skill_cd=4.5, attack="Сгусток магии", passive={"cdr":12,"spell":10}, ptext="Знание: +12% перезарядки и +10% силы заклинаний", desc="Три заклинания на забег: одно разит, два усиливают или проклинают.", unlock=[], idle="staff"},
	"battle": {cls="mage", name="Маг-боец", hp=155, stam=110, move=5.7, skill="Зачарование", skill_cd=8.0, attack="Зачарованный удар", passive={"hp":20,"armor":6}, ptext="Оплот: +20 здоровья, +6% защиты. Парирование щитом вместо уклонения", desc="Покрывает оружие и щит магией. Меч, булава или топор — разный стиль.", unlock=["boss_mage", 1, "Победить любого владыку классом «Маг»"], idle="shield", parry=true},
	"summon": {cls="mage", name="Призыватель", hp=110, stam=100, move=5.7, skill="Поднять мёртвых", skill_cd=6.0, attack="Костяной осколок", passive={"summon":20}, ptext="Повелитель: +20% силы призванных. Эффекты оружия передаются им (30%)", desc="Два вида существ служат одновременно, а павшие встают в строй.", unlock=["graves", 12, "Разрушить 12 надгробий и саркофагов"], idle="staff"},
}
## mesh2 — вторая рука. e — эффект оружия, m — бонусы
const WEAPONS := {
	"bow0": {sub="archer", name="Тисовый лук", mesh="w_bow", dmg=26, t=0.52, m={}, price=0, col=Color(1,0.9,0.7), txt="Верный лук"},
	"bow1": {sub="archer", name="Лук Грозы", mesh="w_bow", dmg=27, t=0.50, m={"e_lightning":35}, price=130, col=Color(1,0.9,0.35), txt="Стрелы бьют молнией"},
	"bow2": {sub="archer", name="Костяной изгиб", mesh="w_bow", dmg=38, t=0.62, m={"e_rot":25,"crit":8}, price=170, col=Color(0.9,0.4,0.3), txt="Тяжёлый лук, сеющий гниль"},
	"xb0": {sub="crossbow", name="Осадный самострел", mesh="w_crossbow", dmg=42, t=0.85, m={}, price=0, col=Color(1,0.85,0.6), txt="Пробивает строй"},
	"xb1": {sub="crossbow", name="Пепельный арбалет", mesh="w_crossbow", dmg=40, t=0.82, m={"e_fire":40}, price=130, col=Color(1,0.45,0.1), txt="Раскалённые болты"},
	"xb2": {sub="crossbow", name="Скорострел", mesh="w_crossbow", dmg=28, t=0.48, m={"aspd":10,"pierce":1}, price=170, col=Color(0.6,0.9,1), txt="Быстрый затвор, +1 пробивание"},
	"dg0": {sub="dagger", name="Метательные ножи", mesh="w_dagger", mesh2="w_dagger", dmg=11, t=0.46, m={}, price=0, col=Color(0.9,0.9,1), txt="5 ножей конусом"},
	"dg1": {sub="dagger", name="Жала гадюки", mesh="w_dagger", mesh2="w_dagger", dmg=11, t=0.44, m={"e_poison":35}, price=130, col=Color(0.45,0.9,0.2), txt="Сочатся ядом"},
	"dg2": {sub="dagger", name="Осколки ночи", mesh="w_dagger", mesh2="w_dagger", dmg=15, t=0.5, m={"e_dark":25,"critd":30}, price=170, col=Color(0.55,0.25,1), txt="Тьма и страшные криты"},
	"gr0": {sub="great", name="Рыцарский двуручник", mesh="w_great", dmg=52, t=0.92, m={}, price=0, col=Color(1,0.95,0.85), txt="Тяжёлая сталь"},
	"gr1": {sub="great", name="Мясник Ворот", mesh="w_great2", dmg=66, t=1.08, m={"e_bleed":35}, price=150, col=Color(1,0.25,0.2), txt="Медленнее, рвёт плоть"},
	"gr2": {sub="great", name="Ледяной исполин", mesh="w_great", dmg=56, t=0.95, m={"e_ice":40,"area":10}, price=190, col=Color(0.45,0.85,1), txt="Сковывает льдом"},
	"du0": {sub="dual", name="Парные фальшионы", mesh="w_dual", mesh2="w_dual", dmg=21, t=0.34, m={}, price=0, col=Color(1,0.9,0.8), txt="Быстрые удары вразнобой"},
	"du1": {sub="dual", name="Близнецы Пламени", mesh="w_dual", mesh2="w_dual", dmg=21, t=0.33, m={"e_fire":30}, price=140, col=Color(1,0.45,0.1), txt="Поджигают врагов"},
	"du2": {sub="dual", name="Топоры берсерка", mesh="w_axe", mesh2="w_axe", dmg=29, t=0.42, m={"e_bleed":25,"steal":2}, price=180, col=Color(1,0.2,0.15), txt="Тяжелее, пьют кровь"},
	"ka0": {sub="katana", name="Безымянная катана", mesh="w_katana", dmg=32, t=0.46, m={"e_bleed":15}, price=0, col=Color(1,0.75,0.75), txt="Острее бритвы"},
	"ka1": {sub="katana", name="Морозная луна", mesh="w_katana", dmg=33, t=0.46, m={"e_ice":45}, price=140, col=Color(0.45,0.85,1), txt="Холод сковывает"},
	"ka2": {sub="katana", name="Небесный раскат", mesh="w_katana", dmg=35, t=0.44, m={"e_lightning":45,"crit":6}, price=190, col=Color(1,0.9,0.35), txt="Молния в каждом разрезе"},
	"st0": {sub="staff", name="Посох ученика", mesh="w_staff", gem="w_staff_gem", dmg=22, t=0.5, m={}, price=0, col=Color(0.45,0.65,1), txt="Чистая магия"},
	"st1": {sub="staff", name="Жезл Солнца", mesh="w_staff2", dmg=25, t=0.54, m={"e_fire":35,"spell":10}, price=140, col=Color(1,0.55,0.15), txt="Огонь и +10% силы заклинаний"},
	"st2": {sub="staff", name="Посох Бездны", mesh="w_staff", gem="w_staff_gem", dmg=27, t=0.52, m={"e_dark":35,"cdr":10}, price=190, col=Color(0.6,0.25,1), txt="Тьма и ускорение заклинаний"},
	"bm0": {sub="battle", name="Меч и щит", mesh="w_sword", mesh2="w_shield", dmg=33, t=0.5, m={}, price=0, col=Color(0.4,0.75,1), style="sword", txt="Одноручный меч: лёгкие быстрые удары"},
	"bm1": {sub="battle", name="Булава света", mesh="w_mace", mesh2="w_shield", dmg=55, t=0.86, m={"area":15}, price=140, col=Color(1,0.85,0.4), style="mace", txt="Булава: массивно и медленно, каждый удар — взрыв магии"},
	"bm2": {sub="battle", name="Топор ветров", mesh="w_axe", mesh2="w_shield2", dmg=41, t=0.62, m={"e_ice":20}, price=170, col=Color(0.5,1,0.85), style="axe", txt="Топор: каждый третий удар бросает лезвие ветра"},
	"su0": {sub="summon", name="Посох костей", mesh="w_skullstaff", dmg=19, t=0.55, m={}, price=0, col=Color(0.4,0.95,0.55), txt="Скелеты и волки"},
	"su1": {sub="summon", name="Посох чумы", mesh="w_skullstaff", dmg=21, t=0.55, m={"e_poison":40}, price=140, col=Color(0.55,0.95,0.15), txt="Отравляет сам и через слуг"},
	"su2": {sub="summon", name="Ледяной череп", mesh="w_skullstaff", dmg=23, t=0.56, m={"e_ice":40,"summon":15}, price=190, col=Color(0.45,0.85,1), txt="Холодная армия"},
}
## Талисманы привязаны к подклассу: не более трёх вариантов
const TALIS := {
	"archer": [["Перо сокола", {"move":10,"u_wind":1}, "Попадания ускоряют бег"], ["Тетива бури", {"aspd":14,"u_rain":1}, "Ливень плотнее"], ["Глаз орла", {"crit":12,"critd":25}, "Точность и смертельные криты"]],
	"crossbow": [["Стальной ворот", {"pierce":2,"dmg":10}, "Болты летят дальше сквозь строй"], ["Пороховая гильза", {"u_boom":1}, "Болты взрываются"], ["Прицел мастера", {"critd":45,"crit":6}, "Криты сокрушают"]],
	"dagger": [["Клык тени", {"dash":1,"u_ghost":1}, "Рывок рассыпает кинжалы"], ["Перстень фокусника", {"u_fan":1,"aspd":8}, "Больше кинжалов"], ["Капля яда", {"e_poison":35}, "Все клинки отравлены"]],
	"great": [["Сердце горы", {"hp":35,"armor":8}, "Живучесть исполина"], ["Око вихря", {"u_whirl":1,"area":8}, "Вихрь дольше"], ["Осколок земли", {"u_quake":1}, "Третий удар раскалывает землю"]],
	"dual": [["Клык берсерка", {"u_rage":1}, "Ярость ещё сильнее"], ["Кровавая пряжка", {"steal":4}, "Удары лечат"], ["Знак дуэлянта", {"parry":40,"u_counter":1}, "Парировать легче, контрудар мощнее"]],
	"katana": [["Лепесток сакуры", {"u_bloom":1,"e_bleed":15}, "Эффекты взрываются цветением"], ["Лунный камень", {"u_moon":1}, "Каждый третий разрез шлёт волну"], ["Ножны тишины", {"u_iai":1,"cdr":12}, "Иайдо сильнее"]],
	"staff": [["Кристалл эха", {"u_echo":1}, "Заклинание может повториться"], ["Песочные часы", {"cdr":22}, "Заклинания чаще"], ["Гримуар", {"spell":28}, "Заклинания сильнее"]],
	"battle": [["Рунный щит", {"u_bulwark":1,"parry":25}, "Парирование лечит"], ["Искра творца", {"u_infuse":1}, "Зачарование сильнее"], ["Сигил взрыва", {"u_nova":1,"area":10}, "Взрывы шире"]],
	"summon": [["Колокол мёртвых", {"u_corpse":1}, "Поднимает больше павших"], ["Венец орды", {"u_horde":1}, "+1 существо каждого вида"], ["Кровная клятва", {"u_pact":1,"hp":15}, "Слуги крепче и злее"]],
}
const BASE_MODS := {"dmg":[5,9], "aspd":[4,8], "area":[5,9], "move":[4,7], "hp":[10,18], "crit":[3,5], "critd":[8,16], "armor":[3,5], "regen":[0.4,0.8], "coin":[8,16], "cdr":[4,8], "stam":[8,16]}
const RING_NAMES := {"dmg":"Кольцо силы","aspd":"Кольцо ветра","area":"Кольцо размаха","move":"Кольцо странника","hp":"Кольцо жизни","crit":"Кольцо остроты","critd":"Кольцо палача","armor":"Кольцо камня","regen":"Кольцо родника","coin":"Кольцо алчности","cdr":"Кольцо мысли","stam":"Кольцо дыхания"}
const AMU_NAMES := {"dmg":"Амулет ярости","aspd":"Амулет вихря","area":"Амулет простора","move":"Амулет гонца","hp":"Амулет сердца","crit":"Амулет глаза","critd":"Амулет клыка","armor":"Амулет щита","regen":"Амулет росы","coin":"Амулет купца","cdr":"Амулет разума","stam":"Амулет лёгких"}
## Уникальные кольца: редкость повышает шанс добавить базовое усиление
const UNIQ := [
	["Кольцо молний быстрых ног", {"sp_move":1}, "Урон растёт на 60% от бонуса скорости бега"], ["Перстень скупца", {"sp_coin":1}, "+урон в размере 20% от числа монет (до +60)"], ["Кровь берсерка", {"sp_berserk":1}, "До +60% урона при потере здоровья"],
	["Кольцо кровопийцы", {"steal":4,"e_bleed":15}, "Вампиризм и кровотечение"], ["Печать бездны", {"e_dark":35}, "Удары несут тьму"], ["Слеза зимы", {"e_ice":35}, "Удары замораживают"], ["Осколок грома", {"e_lightning":35}, "Удары бьют молнией"], ["Уголёк", {"e_fire":35}, "Удары поджигают"], ["Гнилое сердце", {"e_rot":30}, "Удары заражают гнилью"], ["Зуб аспида", {"e_poison":35}, "Удары отравляют"],
	["Кольцо последнего шанса", {"sp_revive":1}, "Раз за локацию спасает от смерти"], ["Терновый венец", {"sp_thorns":1}, "Возвращает 60% полученного урона"], ["Кольцо жатвы", {"sp_boom":1}, "Убитые враги взрываются"],
]
## Усиления при повышении уровня: [название, моды за ранг, макс. ранг, описание]
const UPS := {
	"dmg": ["Мощь", {"dmg":10}, 6, "Сила атаки"], "aspd": ["Проворство", {"aspd":8}, 5, "Скорость атаки"], "area": ["Размах", {"area":10}, 4, "Радиус атаки"], "move": ["Лёгкость", {"move":6}, 4, "Скорость бега"], "hp": ["Живучесть", {"hp":20}, 6, "Здоровье"], "crit": ["Меткость", {"crit":5,"critd":10}, 5, "Криты"], "armor": ["Стойкость", {"armor":5,"regen":0.4}, 4, "Защита и регенерация"], "cdr": ["Сосредоточенность", {"cdr":8,"spell":6}, 4, "Умения чаще и сильнее"], "coin": ["Алчность", {"coin":20,"luck":8}, 3, "Больше добычи"],
	"e_bleed": ["Кровавая жатва", {"e_bleed":20}, 3, "Кровотечение: серия ран вскрывается разом"], "e_dark": ["Касание тьмы", {"e_dark":18}, 3, "Тьма: цель получает больше урона и лечит вас"], "e_ice": ["Ледяное сердце", {"e_ice":20}, 3, "Лёд: замедление и заморозка"], "e_lightning": ["Гнев бури", {"e_lightning":20}, 3, "Молния: разряд перескакивает на соседей"], "e_fire": ["Пламя", {"e_fire":20}, 3, "Огонь: горение, переходит при смерти"], "e_poison": ["Яд", {"e_poison":20}, 3, "Яд: накапливается и долго ранит"], "e_rot": ["Гниль", {"e_rot":18}, 3, "Гниль: % здоровья и ослабление атак"],
	"u_rain": ["Плотный ливень", {"u_rain":1}, 3, "+40% стрел в ливне", "archer"], "u_multi": ["Двойная тетива", {"u_multi":1}, 3, "+1 стрела за выстрел", "archer"], "u_wind": ["Бег по ветру", {"u_wind":1}, 2, "Попадания дают +15% скорости бега", "archer"],
	"u_pierce": ["Бронебой", {"pierce":2,"dmg":6}, 3, "+2 пробивания", "crossbow"], "u_boom": ["Разрывной болт", {"u_boom":1}, 3, "Болт взрывается в конце пути", "crossbow"], "u_volley": ["Полный колчан", {"u_volley":1}, 3, "+2 болта в залпе", "crossbow"],
	"u_fan": ["Широкий веер", {"u_fan":1}, 3, "+2 кинжала", "dagger"], "u_return": ["Возвращение", {"u_return":1}, 1, "Кинжалы летят обратно сквозь врагов", "dagger"], "u_ghost": ["Танец теней", {"u_ghost":1}, 3, "Рывок рассыпает кинжалы вокруг", "dagger"],
	"u_whirl": ["Буря стали", {"u_whirl":1}, 3, "Вихрь дольше и шире", "great"], "u_quake": ["Раскол земли", {"u_quake":1}, 3, "Третий удар поднимает волну камня", "great"], "u_giant": ["Исполин", {"area":8,"dmg":8,"hp":10}, 3, "Радиус, урон и здоровье", "great"],
	"u_rage": ["Багровая пелена", {"u_rage":1}, 3, "Берсерк: +35% к максимуму бонуса", "dual"], "u_flurry": ["Шквал", {"u_flurry":1}, 3, "+20% шанс двойного удара", "dual"], "u_counter": ["Ответный удар", {"u_counter":1}, 3, "Парирование взрывается уроном", "dual"],
	"u_iai": ["Безмолвный разрез", {"u_iai":1}, 3, "Иайдо: +40% урона и дальности", "katana"], "u_bloom": ["Цветение", {"u_bloom":1}, 3, "Сработавший эффект взрывается лепестками", "katana"], "u_moon": ["Лунный срез", {"u_moon":1}, 3, "Третий разрез выпускает волну", "katana"],
	"u_spell": ["Архимаг", {"spell":22}, 4, "Сила заклинаний", "staff"], "u_echo": ["Эхо заклинаний", {"u_echo":1}, 3, "+20% шанс повторить заклинание", "staff"], "u_orb": ["Раздвоение", {"u_orb":1}, 3, "+1 сгусток магии", "staff"],
	"u_infuse": ["Глубокое зачарование", {"u_infuse":1}, 3, "Магия оружия сильнее и дольше", "battle"], "u_bulwark": ["Живой щит", {"u_bulwark":1}, 3, "Парирование лечит", "battle"], "u_nova": ["Рунный взрыв", {"u_nova":1}, 3, "Взрывы магии шире и мощнее", "battle"],
	"u_horde": ["Орда", {"u_horde":1}, 2, "+1 существо каждого вида", "summon"], "u_corpse": ["Некромантия", {"u_corpse":1}, 3, "Поднимает больше павших", "summon"], "u_pact": ["Тёмный договор", {"u_pact":1}, 4, "Слуги: +25% урона и здоровья", "summon"],
}
const ACTIVES := {
	"wave": ["Огненная волна", 9.0, "Веер пламени сжигает врагов впереди", "fire"], "nova": ["Ледяная нова", 11.0, "Замораживает всех вокруг", "ice"], "chain": ["Цепная молния", 7.0, "Разряд скачет между врагами", "lightning"], "cry": ["Боевой клич", 16.0, "+35% урона и скорости атаки на 7 с", "bleed"], "totem": ["Тотем жизни", 20.0, "Лечит вас, пока вы рядом", "poison"], "step": ["Теневой шаг", 8.0, "Мгновенный рывок с ударом тьмы", "dark"],
}
const SPELLS := {
	"meteor": ["Метеор", 7.0, "Урон: огненный камень с небес", "fire", "dmg"], "bolt": ["Грозовое копьё", 5.5, "Урон: молния пронзает всех на линии", "lightning", "dmg"], "void": ["Чёрная звезда", 9.0, "Урон: воронка тьмы стягивает и рвёт", "dark", "dmg"],
	"haste": ["Ускорение", 16.0, "Бафф: +30% скорости бега и атаки, 8 с", "lightning", "buff"], "skin": ["Каменная кожа", 18.0, "Бафф: −45% получаемого урона, 7 с", "ice", "buff"], "pact": ["Кровавый пакт", 17.0, "Бафф: +40% урона и вампиризм, 7 с", "bleed", "buff"],
	"weak": ["Проклятие слабости", 14.0, "Дебафф: враги наносят на 40% меньше", "dark", "debuff"], "bind": ["Ледяные оковы", 13.0, "Дебафф: обездвиживает врагов", "ice", "debuff"], "plague": ["Поветрие", 13.0, "Дебафф: гниль и яд по области", "rot", "debuff"],
}
const META := {
	"m_hp": ["Стойкость рода", 8, "+8 здоровья", [40,70,110,160,220], {"hp":8}], "m_dmg": ["Память клинка", 4, "+4% урона", [50,90,140,200,280], {"dmg":4}], "m_flask": ["Глубокая фляга", 1, "+1 глоток фляги", [90,220], {"flask":1}], "m_gold": ["Старый кошель", 25, "+25 монет в начале", [40,80,130], {}],
	"m_reroll": ["Нити судьбы", 1, "+1 рерол в начале", [70,150,260], {}], "m_luck": ["Знак удачи", 8, "+8% удачи", [60,120,200], {"luck":8}], "m_echo": ["Голос эха", 10, "+10% эха за забег", [80,160,280], {}], "m_stam": ["Второе дыхание", 6, "+6 выносливости", [40,80,140], {"stam":6}],
}
const BIOMES := ["Золотая роща", "Павший город", "Обитель скорби"]
const BIOME_SUB := ["Свет ещё не покинул эти поля", "Рынок, где торговали жизнью", "Лечебница, ставшая склепом"]
## Поведение: melee, lunge, ranged, caster, brute
const FOES := {
	"peasant": {name="Осквернённый", hp=78, dmg=13, spd=3.4, ai="melee", rng=1.9, wind=0.55, rec=0.75, w="w_pitch", xp=9, r=0.4, clip="thrust"},
	"wolf": {name="Гнилой волк", hp=58, dmg=12, spd=5.8, ai="lunge", rng=4.6, wind=0.5, rec=0.9, w="", xp=9, r=0.5, clip=""},
	"thorn": {name="Терновый стрелок", hp=62, dmg=14, spd=3.0, ai="ranged", rng=11.0, wind=0.8, rec=1.3, w="w_bow", hand="l", xp=11, r=0.4, clip="bow", proj="thorn"},
	"brute": {name="Древесный громила", hp=300, dmg=30, spd=2.6, ai="brute", rng=2.7, wind=0.95, rec=1.2, w="w_hammer", xp=32, r=0.75, scale=1.25, poise=90, clip="slam"},
	"soldier": {name="Павший латник", hp=125, dmg=18, spd=3.5, ai="melee", rng=2.0, wind=0.55, rec=0.8, w="w_sword", w2="w_shield2", xp=15, r=0.42, clip="slash", guard=true, poise=40},
	"spear": {name="Копейщик", hp=95, dmg=20, spd=3.7, ai="melee", rng=2.9, wind=0.6, rec=0.8, w="w_spear", xp=14, r=0.4, clip="thrust"},
	"pyro": {name="Поджигатель", hp=88, dmg=21, spd=3.0, ai="caster", rng=10.0, wind=1.0, rec=1.6, w="w_staff2", xp=17, r=0.4, clip="cast", eff="fire"},
	"exec": {name="Палач", hp=430, dmg=38, spd=2.8, ai="brute", rng=3.0, wind=0.95, rec=1.1, w="w_execaxe", xp=45, r=0.7, scale=1.2, poise=110, clip="slam"},
	"skel": {name="Костяк", hp=88, dmg=18, spd=3.8, ai="melee", rng=2.0, wind=0.5, rec=0.7, w="w_sword", xp=14, r=0.38, clip="slash"},
	"ghoul": {name="Упырь", hp=80, dmg=19, spd=5.4, ai="lunge", rng=4.0, wind=0.42, rec=0.8, w="", xp=15, r=0.42, clip="claw"},
	"plague": {name="Чумной лекарь", hp=115, dmg=21, spd=3.2, ai="caster", rng=9.5, wind=0.9, rec=1.5, w="w_lantern", xp=19, r=0.42, clip="cast", eff="poison"},
	"wraith": {name="Плакальщица", hp=98, dmg=23, spd=4.4, ai="ranged", rng=8.0, wind=0.8, rec=1.4, w="", xp=19, r=0.4, clip="cast", proj="soul", ghost=true},
}
const BIOME_FOES := [["peasant","peasant","wolf","wolf","thorn","brute"], ["soldier","soldier","spear","spear","pyro","exec"], ["skel","skel","ghoul","ghoul","plague","wraith"]]
const BOSSES := [
	{id="boss1", name="Альдрек, Страж корней", hp=2100, dmg=30, spd=3.6, scale=1.75, r=1.1, w="w_hammer", eff="poison", col=Color(0.75,0.85,0.2)},
	{id="boss2", name="Мессар, Багровый маршал", hp=3000, dmg=36, spd=4.4, scale=1.65, r=0.95, w="w_bossspear", eff="fire", col=Color(1.0,0.4,0.1)},
	{id="boss3", name="Верховный хирург Вальтер", hp=3900, dmg=42, spd=4.0, scale=1.8, r=1.1, w="w_saw", eff="rot", col=Color(0.35,0.9,0.7)},
]

static func mod_text(m: Dictionary) -> String:
	var out := []
	for k in m:
		if STAT.has(k):
			var v: float = m[k]; out.append("%s %s%s%s" % [STAT[k][0], "+" if v >= 0 else "−", str(absf(v)) if fmod(absf(v), 1.0) > 0.01 else str(int(absf(v))), STAT[k][1]])
	return "\n".join(out)
static func roll_rarity(luck: float) -> int:
	var r := randf() * (1.0 / (1.0 + luck * 0.01)); return 3 if r < 0.035 else (2 if r < 0.13 else (1 if r < 0.40 else 0))
static func base_item(kind: String, luck := 0.0) -> Dictionary:
	var rar := roll_rarity(luck); var k: String = BASE_MODS.keys().pick_random(); var q: Array = BASE_MODS[k]
	var v: float = randf_range(q[0], q[1]) * [1.0, 1.55, 2.2, 3.1][rar] * (1.35 if kind == "amulet" else 1.0); v = snappedf(v, 0.1) if k == "regen" else roundf(v)
	return {kind=kind, name=(AMU_NAMES if kind == "amulet" else RING_NAMES)[k], rar=rar, mods={k: v}, desc="", price=[35,65,120,210][rar]}
static func uniq_ring(luck := 0.0) -> Dictionary:
	var u: Array = UNIQ.pick_random(); var rar := clampi(roll_rarity(luck + 25.0), 1, 3); var m: Dictionary = (u[1] as Dictionary).duplicate()
	if randf() < [0.0, 0.35, 0.65, 1.0][rar]:
		var b := base_item("ring", luck); for k in b.mods: m[k] = m.get(k, 0) + b.mods[k]
	return {kind="ring", name=u[0], rar=rar, mods=m, desc=u[2], uniq=true, price=[0,140,200,290][rar]}
static func talisman(sub: String, i := -1) -> Dictionary:
	if i < 0: i = randi() % 3
	var t: Array = TALIS[sub][i]; return {kind="talisman", name=t[0], rar=2, mods=(t[1] as Dictionary).duplicate(), desc=t[2], sub=sub, uniq=true, price=220}
static func starter_talisman(sub: String) -> Dictionary:
	return {kind="talisman", name="Потёртый талисман", rar=0, mods={"dmg":3,"hp":5}, desc="Память о доме. %s" % SUBS[sub].name, sub=sub, price=10}
static func weapon_item(id: String) -> Dictionary:
	var w: Dictionary = WEAPONS[id]; return {kind="weapon", id=id, name=w.name, rar=0 if w.price == 0 else (1 if w.price < 160 else 2), mods=w.m, desc="%s\nУрон %d · темп %.2f с" % [w.txt, w.dmg, w.t], price=maxi(w.price, 20), sub=w.sub}
