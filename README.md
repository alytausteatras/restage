# Rekvizito ir kostiumų nuoma (beta)

Alytaus miesto teatro rekvizito, kostiumų ir dekoracijų nuomos katalogas.

Puslapis: https://alytausteatras.github.io/restage/

## Failai

| Failas | Kas jame |
|---|---|
| `index.html` | Katalogas: paieška, filtrai, kalendorius, užsakymas ir užklausa |
| `kainodara.html` | Kainodaros aprašymas |
| `data/items.json` | **Visi daiktai ir nustatymai.** Čia pridedami nauji daiktai |
| `img/` | Daiktų nuotraukos |

## Kaip pridėti naują daiktą

1. Įkelkite nuotrauką į aplanką `img/` (**Add file → Upload files**). Rinkitės JPG arba WebP formatą, iki ~300 KB, kvadratinę arba 4:3. Failo pavadinime nenaudokite tarpų ir lietuviškų raidžių, pvz., `img/raudona-kede.jpg`.
2. Atidarykite `data/items.json` ir paspauskite pieštuką ✏️.
3. Nukopijuokite vieną daikto eilutę (nuo `{` iki `},`), įklijuokite ją sąrašo pabaigoje ir pakeiskite reikšmes.
4. Paspauskite **Commit changes**. Po 1–2 minučių daiktas atsiras puslapyje.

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

**Svarbu:** tekstas rašomas tarp kabučių `" "`, skaičiai be kabučių, dešimtainė dalis skiriama tašku (`1.5`). Po kiekvieno daikto, išskyrus paskutinį, dedamas kablelis. Jei padarysite klaidą, katalogas parašys „Nepavyko įkelti katalogo“. Tada atidarykite `data/items.json` → **History** ir grąžinkite ankstesnę versiją.

## Nustatymai

Failo `data/items.json` pradžioje, skiltyje `nustatymai`:

- `el_pastas` – kur siunčiamos užklausos ir pasiūlymai;
- `uzsakymo_mokestis`, `kostiumo_valymas` – sumos eurais;
- `ilgiausia_nuoma_paru` – ilgiausia nuomos trukmė.

### Pardavėjo rekvizitai sąskaitoms

Skiltyje `nustatymai` → `pardavejas` įrašyti teatro rekvizitai, kurie rodomi sąskaitose. **Įrašykite `banko_saskaita` ir `bankas`**, kad pirkėjas matytų, kur mokėti. `apmokejimo_terminas_dienu` nustato, per kiek dienų reikia apmokėti.

## Sąskaitos juridiniams asmenims

- **Užsakovas** užklausos formoje pasirenka „Juridinis asmuo“ ir įrašo įmonės rekvizitus. Išsiuntęs užklausą, jis gali atsisiųsti **išankstinę sąskaitą** (PDF). Ji skirta apmokėjimui ir nėra buhalterinis dokumentas.
- **Teatro darbuotojas** gauna laišką su „Užsakymo nuoroda“. Ją atidarius, užsakymas ir užsakovo rekvizitai užpildomi automatiškai (darbuotojo režimas). Paspaudus **Sąskaita**, įrašoma serija, numeris, data ir išrašiusio asmens vardas, o **sąskaita faktūra** atsisiunčiama kaip PDF.
- Darbuotojo režimą galima atidaryti ir be nuorodos: prie adreso pridėkite `?darbuotojas`.

## Pardavimas ir atidavimas

Daiktas gali turėti kelis būdus, pvz. `"budai": ["nuoma", "atidavimas"]`: dideles dekoracijas galima ir trumpam išsinuomoti, ir pasiimti visam laikui. Rezervuotas pasiimti daiktas tuo metu nenuomojamas.

1. Pirkėjas įsideda daiktą į krepšelį ir išsiunčia užklausą. Laiške yra „Užsakymo nuoroda“.
2. Savininkas patvirtina sandorį: atidaro nuorodą (darbuotojo režimas), daikto lange įrašo, iki kada atsiimti, ir paspaudžia **Patvirtinti sandorį**. Puslapis parodo eilutę, kurią reikia įrašyti į `data/items.json`, pvz. `"busena": "rezervuota", "rezervuota_iki": "2027-01-08"`. Įrašius, kataloge daiktas rodomas kaip rezervuotas.
3. Jei pirkėjas daiktą atsiima, savininkas paspaudžia **Sandoris įvyko** ir įrašo `"busena": "baigta"`. Daiktas dingsta iš katalogo.
4. Jei pirkėjas iki nurodytos datos neatsiima, nieko daryti nereikia: po tos datos daiktas automatiškai vėl rodomas kaip laisvas.
