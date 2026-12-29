-- Pradiniai duomenys iš data/items.json (2026-12-29). Esamų įrašų neperrašo.
insert into public.nustatymai (id, duomenys) values (1, $j${
 "el_pastas": "rinkodara@alytausteatras.lt",
 "telefonas": "",
 "uzsakymo_mokestis": 15,
 "kostiumo_valymas": 8,
 "ilgiausia_nuoma_paru": 30,
 "apmokejimo_terminas_dienu": 7,
 "pardavejas": {
  "pavadinimas": "Alytaus miesto teatras, BĮ",
  "kodas": "191059358",
  "adresas": "Rotušės a. 2, LT-62141 Alytus",
  "banko_saskaita": "",
  "bankas": ""
 }
}$j$::jsonb) on conflict (id) do nothing;
insert into public.daiktai (id,pavadinimas,kategorija,budai,verte,pardavimo_kaina,ku,ks,dydzio_klase,piesinys,nuotrauka,aprasymas,matmenys,dydis,savininkas,pridetas,uzimta,busena,rezervuota_iki,eile)
select id,pavadinimas,kategorija,budai,verte,pardavimo_kaina,ku,ks,dydzio_klase,piesinys,nuotrauka,aprasymas,matmenys,dydis,savininkas,pridetas,uzimta,busena,rezervuota_iki,eile from jsonb_populate_recordset(null::public.daiktai, $j$[
 {
  "id": "kede",
  "pavadinimas": "Medinė kėdė „Viena“",
  "kategorija": "Rekvizitas",
  "budai": [
   "nuoma",
   "pardavimas"
  ],
  "verte": 25,
  "pardavimo_kaina": 30,
  "ku": 1,
  "ks": 1,
  "dydzio_klase": "S",
  "piesinys": "chair",
  "nuotrauka": "https://unsplash.com/photos/Xlt6nIXpeb4/download?force=true&w=800",
  "aprasymas": "Lenkto medžio kėdė, tinka buitinėms ir epochos scenoms.",
  "matmenys": "45 × 50 × 90 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-11-02",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 10
 },
 {
  "id": "barokas",
  "pavadinimas": "Baroko suknelė",
  "kategorija": "Kostiumas",
  "budai": [
   "nuoma",
   "pardavimas"
  ],
  "verte": 120,
  "pardavimo_kaina": 150,
  "ku": 1.5,
  "ks": 1,
  "dydzio_klase": "S",
  "piesinys": "dress",
  "nuotrauka": "https://unsplash.com/photos/328EHr8HIg4/download?force=true&w=800",
  "aprasymas": "Sukurta spektakliui. Po kiekvienos nuomos valoma.",
  "matmenys": "",
  "dydis": "40–42",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-11-20",
  "uzimta": [
   [
    "2026-12-18",
    "2026-12-22"
   ]
  ],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 20
 },
 {
  "id": "kolona",
  "pavadinimas": "Dekoratyvinė kolona",
  "kategorija": "Dekoracija",
  "budai": [
   "nuoma",
   "atidavimas"
  ],
  "verte": 180,
  "pardavimo_kaina": null,
  "ku": 1,
  "ks": 1.3,
  "dydzio_klase": "M",
  "piesinys": "column",
  "nuotrauka": "https://images.unsplash.com/photo-1489272889853-8093472c6f42?auto=format&fit=crop&w=800&q=70",
  "aprasymas": "Lengva konstrukcija, išardoma į dvi dalis.",
  "matmenys": "Ø 40 cm, aukštis 220 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-10-15",
  "uzimta": [
   [
    "2027-01-10",
    "2027-01-15"
   ]
  ],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 30
 },
 {
  "id": "sienele",
  "pavadinimas": "Scenos sienelė su durimis",
  "kategorija": "Dekoracija",
  "budai": [
   "nuoma",
   "pardavimas"
  ],
  "verte": 900,
  "pardavimo_kaina": 950,
  "ku": 1,
  "ks": 1.6,
  "dydzio_klase": "L",
  "piesinys": "wall",
  "nuotrauka": "https://images.unsplash.com/photo-1570918946335-12d65a6d85db?auto=format&fit=crop&w=800&q=70",
  "aprasymas": "Rėmas su veikiančiomis durimis. Montuoja teatro specialistas.",
  "matmenys": "400 × 300 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-09-30",
  "uzimta": [
   [
    "2026-12-28",
    "2027-01-05"
   ]
  ],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 40
 },
 {
  "id": "karuna",
  "pavadinimas": "Karaliaus karūna",
  "kategorija": "Rekvizitas",
  "budai": [
   "nuoma"
  ],
  "verte": 65,
  "pardavimo_kaina": null,
  "ku": 2,
  "ks": 1.3,
  "dydzio_klase": "S",
  "piesinys": "crown",
  "nuotrauka": "https://unsplash.com/photos/-6nDec_KT7U/download?force=true&w=800",
  "aprasymas": "Rankų darbo, pagaminta teatro dirbtuvėse. Nebeatkuriama.",
  "matmenys": "Ø 20 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-11-28",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 50
 },
 {
  "id": "gramofonas",
  "pavadinimas": "Senovinis gramofonas",
  "kategorija": "Rekvizitas",
  "budai": [
   "nuoma"
  ],
  "verte": 350,
  "pardavimo_kaina": null,
  "ku": 2,
  "ks": 1.6,
  "dydzio_klase": "S",
  "piesinys": "phono",
  "nuotrauka": "https://images.unsplash.com/photo-1536437155202-feece465c323?auto=format&fit=crop&w=800&q=70",
  "aprasymas": "Autentiškas, veikiantis. Trapus.",
  "matmenys": "40 × 40 × 60 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-10-05",
  "uzimta": [
   [
    "2026-12-14",
    "2026-12-17"
   ]
  ],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 60
 },
 {
  "id": "lempa",
  "pavadinimas": "Stalinė lempa su gaubtu",
  "kategorija": "Rekvizitas",
  "budai": [
   "atidavimas"
  ],
  "verte": 45,
  "pardavimo_kaina": null,
  "ku": 1,
  "ks": 1.3,
  "dydzio_klase": "S",
  "piesinys": "lamp",
  "nuotrauka": "https://unsplash.com/photos/ErdwiH0mkOw/download?force=true&w=800",
  "aprasymas": "Veikianti, su standartiniu E27 lizdu.",
  "matmenys": "Ø 35 cm, aukštis 60 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-12-01",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 70
 },
 {
  "id": "stalas",
  "pavadinimas": "Ąžuolinis stalas",
  "kategorija": "Rekvizitas",
  "budai": [
   "nuoma",
   "pardavimas"
  ],
  "verte": 150,
  "pardavimo_kaina": 170,
  "ku": 1,
  "ks": 1.3,
  "dydzio_klase": "M",
  "piesinys": "table",
  "nuotrauka": "https://images.unsplash.com/photo-1764076327046-fe35f955cba1?auto=format&fit=crop&w=800&q=70",
  "aprasymas": "Masyvus stalas, kojos nuimamos.",
  "matmenys": "160 × 80 × 75 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-08-21",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 80
 },
 {
  "id": "cilindras",
  "pavadinimas": "Juodas cilindras",
  "kategorija": "Kostiumas",
  "budai": [
   "nuoma",
   "pardavimas"
  ],
  "verte": 35,
  "pardavimo_kaina": 40,
  "ku": 1,
  "ks": 1,
  "dydzio_klase": "S",
  "piesinys": "hat",
  "nuotrauka": "https://unsplash.com/photos/bzrwJrUAy8g/download?force=true&w=800",
  "aprasymas": "Klasikinė vyriška skrybėlė.",
  "matmenys": "",
  "dydis": "57–58",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-12-05",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 90
 },
 {
  "id": "veidrodis",
  "pavadinimas": "Veidrodis auksiniu rėmu",
  "kategorija": "Dekoracija",
  "budai": [
   "nuoma",
   "pardavimas"
  ],
  "verte": 220,
  "pardavimo_kaina": 240,
  "ku": 1.5,
  "ks": 1.6,
  "dydzio_klase": "M",
  "piesinys": "mirror",
  "nuotrauka": "https://unsplash.com/photos/56LyVIvYCqU/download?force=true&w=800",
  "aprasymas": "Raižytas rėmas, tikras stiklas.",
  "matmenys": "70 × 110 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-11-11",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 100
 },
 {
  "id": "lagaminas",
  "pavadinimas": "Odinis lagaminas",
  "kategorija": "Rekvizitas",
  "budai": [
   "atidavimas"
  ],
  "verte": 40,
  "pardavimo_kaina": null,
  "ku": 1,
  "ks": 1,
  "dydzio_klase": "S",
  "piesinys": "suitcase",
  "nuotrauka": "https://unsplash.com/photos/PB17Bdv5tGw/download?force=true&w=800",
  "aprasymas": "Senovinis kelioninis lagaminas su sagtimis.",
  "matmenys": "60 × 40 × 20 cm",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-10-28",
  "uzimta": [],
  "busena": "rezervuota",
  "rezervuota_iki": "2027-01-08",
  "eile": 110
 },
 {
  "id": "frakas",
  "pavadinimas": "Vyriškas frakas",
  "kategorija": "Kostiumas",
  "budai": [
   "nuoma",
   "pardavimas"
  ],
  "verte": 95,
  "pardavimo_kaina": 110,
  "ku": 1.5,
  "ks": 1,
  "dydzio_klase": "S",
  "piesinys": "coat",
  "nuotrauka": "https://unsplash.com/photos/AYuGyjeEbkY/download?force=true&w=800",
  "aprasymas": "Siūtas spektakliui, su liemene.",
  "matmenys": "",
  "dydis": "50–52",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-11-15",
  "uzimta": [
   [
    "2026-12-24",
    "2026-12-27"
   ]
  ],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 120
 },
 {
  "id": "zirgas",
  "pavadinimas": "Tikro dydžio žirgas",
  "kategorija": "Dekoracija",
  "budai": [
   "nuoma"
  ],
  "verte": 1200,
  "pardavimo_kaina": null,
  "ku": 2,
  "ks": 1.6,
  "dydzio_klase": "L",
  "piesinys": "horse",
  "nuotrauka": "https://unsplash.com/photos/Bz0jXoGaJRU/download?force=true&w=800",
  "aprasymas": "Tikro dydžio žirgo figūra scenai, parodoms ir renginiams.",
  "matmenys": "Tikro dydžio",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-12-09",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 130
 },
 {
  "id": "geles-stovas",
  "pavadinimas": "Rankų darbo dirbtinės gėlės ant stovo",
  "kategorija": "Dekoracija",
  "budai": [
   "nuoma"
  ],
  "verte": 700,
  "pardavimo_kaina": null,
  "ku": 1.5,
  "ks": 1.6,
  "dydzio_klase": "L",
  "piesinys": "flowers",
  "nuotrauka": "https://unsplash.com/photos/-QHtE6IsLK0/download?force=true&w=800",
  "aprasymas": "Rankų darbo dirbtinių gėlių kompozicija ant stovo.",
  "matmenys": "Aukštis 2 m",
  "dydis": "",
  "savininkas": "Alytaus miesto teatras",
  "pridetas": "2026-12-09",
  "uzimta": [],
  "busena": "aktyvus",
  "rezervuota_iki": null,
  "eile": 140
 }
]$j$::jsonb)
on conflict (id) do nothing;
