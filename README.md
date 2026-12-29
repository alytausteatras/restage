# Rekvizito ir kostiumų nuoma (beta)

Alytaus miesto teatro rekvizito, kostiumų ir dekoracijų nuomos katalogas.

Puslapis: https://alytausteatras.github.io/restage/

## Failai

| Failas | Kas jame |
|---|---|
| `index.html` | Katalogas: paieška, filtrai, kalendorius, užsakymas ir užklausa |
| `kainodara.html` | Kainodaros aprašymas |
| `data/items.json` | Atsarginė katalogo kopija. Rodoma tik tada, kai duomenų bazė nepasiekiama |
| `supabase/` | Duomenų bazės schema, teisės ir pradiniai duomenys |
| `img/` | Daiktų nuotraukos |

## Duomenų bazė (Supabase)

Daiktai ir nustatymai saugomi Supabase projekte `restage`, lentelėse `daiktai` ir `nustatymai`. Katalogą skaityti gali visi, keisti gali tik darbuotojai, įrašyti lentelėje `darbuotojai`.

### Naujas darbuotojas

1. Supabase: **Authentication → Users → Add user → Create new user**, įrašykite el. paštą ir slaptažodį.
2. **SQL Editor**: `insert into public.darbuotojai (user_id) select id from auth.users where email = 'vardas@alytausteatras.lt';`

Darbuotojas prisijungia adresu https://alytausteatras.github.io/restage/?darbuotojas

## Naudotojai ir sandoriai (2 etapas)

Bet kas gali **užsiregistruoti** el. paštu (mygtukas „Prisijungti“ → „Registruotis“). Registruotas naudotojas gali:

- **įkelti savo daiktą** nuomai, pardavimui ar atiduoti („Įkelti daiktą“). Paros kainą gali nurodyti pats; palikus tuščią, taikoma teatro formulė;
- **siųsti užklausas**: krepšelio turinys įrašomas į lentelę `uzklausos`, po vieną eilutę kiekvienam daiktui;
- skiltyje **Paskyra** matyti gautas ir savo užklausas, jas patvirtinti, atmesti, pažymėti įvykdytas ar atšaukti.

Sandorio taisyklės tikrinamos duomenų bazėje (`supabase/schema2.sql`, funkcijos `pateikti_uzklausas` ir `keisti_uzklausa`): negalima užsakyti užimtų datų, rezervuoto ar savo daikto. Patvirtinus nuomą, datos pažymimos užimtomis. Patvirtinus pardavimą ar atidavimą, daiktas rezervuojamas iki nurodytos datos; neatsiėmus laiku, jis vėl laisvas. Pažymėjus „Sandoris įvyko“, daiktas dingsta iš katalogo.

Platformą administruoja atskira įstaiga, kuri teikia administravimo paslaugą teatrui. Jos darbuotojai (lentelė `darbuotojai`) mato **visus** sandorius, tvarko teatro daiktų užklausas, išrašo sąskaitas ir seka mokėjimus: „apmokėta“, „išmokėta savininkui“, „grąžinta pirkėjui“ (funkcija `mokejimo_busena`).

**Mokėjimai.** Visi sandoriai apmokami per platformą. Mokėjimas internetu (Paysera, Montonio ar Stripe Connect) bus prijungtas, kai administruojanti įstaiga pasirašys sutartį su mokėjimų paslaugos teikėju. Iki tol mokėjimo būsenas administratorius žymi rankiniu būdu. Pardavėjai profilyje nurodo IBAN išmokoms.

**Nustatymai** (`nustatymai.duomenys`): `administratorius` — įstaigos rekvizitai sąskaitoms (pavadinimas, kodas, adresas, banko_saskaita, bankas); `komisinis_proc` — platformos mokestis procentais (0, jei neimamas). Darbuotojai gali paslėpti netinkamą naudotojo skelbimą (daikto lange „Paslėpti skelbimą“).

### Būtini Supabase nustatymai

1. **Authentication → URL Configuration → Site URL**: `https://alytausteatras.github.io/restage/`, ir tą patį adresą įrašykite į **Redirect URLs**. Kitaip patvirtinimo laiškų nuorodos neveiks.
2. **Authentication → Emails → SMTP Settings**: prijunkite savo pašto siuntimo paslaugą. Numatytasis Supabase siuntėjas siunčia tik projekto komandos nariams ir labai ribotą kiekį laiškų.
3. Rekomenduojama: **Authentication → Providers → Email → Prevent use of leaked passwords**.

## Kaip pridėti naują teatro daiktą

1. Įkelkite nuotrauką į aplanką `img/` (**Add file → Upload files**). Rinkitės JPG arba WebP formatą, iki ~300 KB, kvadratinę arba 4:3. Failo pavadinime nenaudokite tarpų ir lietuviškų raidžių, pvz., `img/raudona-kede.jpg`.
2. Supabase atidarykite **Table Editor → daiktai → Insert row**, užpildykite laukus ir išsaugokite. Daiktas kataloge atsiranda iš karto.

### Daikto laukai

| Laukas | Paaiškinimas | Pavyzdys |
|---|---|---|
| `id` | Unikalus trumpas kodas be tarpų ir lietuviškų raidžių | `"raudona-kede"` |
| `pavadinimas` | Rodomas pavadinimas | `"Raudona kėdė"` |
| `kategorija` | `Rekvizitas`, `Kostiumas` arba `Dekoracija` | `"Rekvizitas"` |
| `verte` | Daikto vertė eurais (pagal ją skaičiuojama kaina) | `60` |
| `budai` | Ką galima daryti su daiktu: `"nuoma"`, `"pardavimas"`, `"atidavimas"` (vienas ar keli) | `["nuoma", "pardavimas"]` |
| `pardavimo_kaina` | Kaina eurais arba `null`, jei neparduodama | `null` |
| `ku` | Unikalumas: `1`, `1.5` arba `2` | `1` |
| `ks` | Tvarkymas: `1`, `1.3` arba `1.6` | `1` |
| `dydzio_klase` | Transportui: `S` mažas, `M` vidutinis, `L` didelis | `"S"` |
| `nuotrauka` | Kelias iki nuotraukos arba `""` | `"img/raudona-kede.jpg"` |
| `piesinys` | Piešinys, kai nuotraukos nėra (chair, dress, column, wall, crown, phono, lamp, table, hat, mirror, suitcase, coat, horse, flowers) | `"chair"` |
| `aprasymas` | Trumpas aprašymas | |
| `matmenys` | Matmenys arba `""` | `"45 × 50 × 90 cm"` |
| `dydis` | Kostiumo dydis arba `""` | `"40–42"` |
| `savininkas` | Kam priklauso daiktas | `"Alytaus miesto teatras"` |
| `pridetas` | Pridėjimo data (rūšiuojant „Naujausi“) | `"2026-12-09"` |
| `busena` | `"aktyvus"`, `"rezervuota"` arba `"baigta"` (parduotas ar atiduotas daiktas kataloge nerodomas) | `"aktyvus"` |
| `rezervuota_iki` | Iki kada pirkėjas turi atsiimti daiktą. Praėjus datai, daiktas automatiškai vėl prieinamas | `"2027-01-08"` |
| `uzimta` | Užimti laikotarpiai: `[["pradžia", "pabaiga"]]` arba `[]` | `[["2026-12-18", "2026-12-22"]]` |

Laukas `eile` nustato rikiavimą kataloge: mažesnis skaičius rodomas anksčiau.

## Nustatymai

Supabase lentelėje `nustatymai`, lauke `duomenys`:

- `el_pastas` – kur siunčiamos užklausos ir pasiūlymai;
- `uzsakymo_mokestis`, `kostiumo_valymas` – sumos eurais;
- `ilgiausia_nuoma_paru` – ilgiausia nuomos trukmė.

### Pardavėjo rekvizitai sąskaitoms

Lauko `duomenys` dalyje `pardavejas` įrašyti teatro rekvizitai, kurie rodomi sąskaitose. **Įrašykite `banko_saskaita` ir `bankas`**, kad pirkėjas matytų, kur mokėti. `apmokejimo_terminas_dienu` nustato, per kiek dienų reikia apmokėti.

## Sąskaitos juridiniams asmenims

- **Užsakovas** užklausos formoje pasirenka „Juridinis asmuo“ ir įrašo įmonės rekvizitus. Išsiuntęs užklausą, jis gali atsisiųsti **išankstinę sąskaitą** (PDF). Ji skirta apmokėjimui ir nėra buhalterinis dokumentas.
- **Teatro darbuotojas** gauna laišką su „Užsakymo nuoroda“. Ją atidarius ir prisijungus, užsakymas ir užsakovo rekvizitai užpildomi automatiškai (darbuotojo režimas). Paspaudus **Sąskaita**, įrašoma serija, numeris, data ir išrašiusio asmens vardas, o **sąskaita faktūra** atsisiunčiama kaip PDF.
- Darbuotojo režimą galima atidaryti ir be nuorodos: prie adreso pridėkite `?darbuotojas`. Reikia prisijungti darbuotojo paskyra.

## Pardavimas ir atidavimas

Daiktas gali turėti kelis būdus, pvz. `"budai": ["nuoma", "atidavimas"]`: dideles dekoracijas galima ir trumpam išsinuomoti, ir pasiimti visam laikui. Rezervuotas pasiimti daiktas tuo metu nenuomojamas.

1. Pirkėjas įsideda daiktą į krepšelį ir išsiunčia užklausą. Laiške yra „Užsakymo nuoroda“.
2. Darbuotojas atidaro nuorodą, prisijungia, daikto lange įrašo, iki kada atsiimti, ir paspaudžia **Patvirtinti sandorį**. Rezervaciją iš karto mato visi lankytojai.
3. Jei pirkėjas daiktą atsiima, darbuotojas paspaudžia **Sandoris įvyko**. Daiktas dingsta iš katalogo.
4. Jei pirkėjas iki nurodytos datos neatsiima, nieko daryti nereikia: po tos datos daiktas automatiškai vėl rodomas kaip laisvas.

Patvirtintą nuomą darbuotojas įrašo tame pačiame daikto lange: nurodo datas ir paspaudžia **Pažymėti užimta**.
