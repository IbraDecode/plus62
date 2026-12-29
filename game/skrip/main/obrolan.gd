extends RefCounted
## Kalimat warga. Tiap obrolan dua atau tiga kalimat pendek, bergiliran, tanpa menyuruh apa pun.

const NAMA := {
	"rahmat": "Pak Rahmat",
	"kadek": "Kadek",
	"warga1": "Bu Nur",
	"warga2": "Bang Adi",
	"warga3": "Bang Yusuf",
}

const ISI := {
	"rahmat": [
		["Eh, baru pulang? Silaq, duduk dulu.", "Kopinya masih panas, baru saya seduh."],
		["Tadi hujannya deras sekali, ya.", "Untung terpalnya sempat saya turunkan.", "Sekarang sudah adem, enak buat ngobrol."],
		["Pisang gorengnya tinggal sedikit.", "Kalau mau, saya sisihkan dua."],
		["Kalau sore begini gang ramai lagi.", "Saya hafal suara motornya satu-satu."],
		["Kadek sering ngopi di sini kalau bengkel sepi.", "Orangnya teliti. Baut kecil saja dicari sampai ketemu."],
	],
	"kadek": [
		["Halo! Maaf ya, tangan saya penuh oli.", "Salamannya nanti saja."],
		["Motor ini habis kena genangan.", "Saya keringkan dulu, baru dicoba lagi."],
		["Dengar suaranya? Halus, kan.", "Kemarin masih kasar sekali."],
		["Habis hujan begini, rem suka licin sebentar.", "Pelan-pelan saja di tikungan."],
		["Nanti saya mau ngopi di tempat Pak Rahmat.", "Ikut saja kalau lagi santai."],
	],
	"warga1": [
		["Eh, mau ke mana sore-sore?", "Saya cuma jalan sebentar, cari angin."],
		["Jemuran saya basah lagi kena hujan.", "Ya sudah, besok dijemur ulang."],
		["Pohon mangga di kebun mulai berbuah.", "Tinggal sabar menunggu matang."],
	],
	"warga2": [
		["Halo, Bang. Santai?", "Saya juga, mumpung hujannya berhenti."],
		["Hati-hati genangan di depan.", "Kelihatannya dangkal, padahal lumayan."],
		["Sore begini langitnya bagus, ya.", "Awannya baru pecah."],
	],
	"warga3": [
		["Habis hujan, udaranya enak betul.", "Makanya saya pilih jalan kaki."],
		["Warung Pak Rahmat sudah buka?", "Dari tadi saya kepikiran pisang gorengnya."],
		["Jalan besar mulai ramai jam segini.", "Enakan lewat gang, lebih teduh."],
	],
}

static func nama(siapa: String) -> String:
	return NAMA.get(siapa, "Warga")

static func ambil(siapa: String, giliran: int) -> Array:
	var isi: Array = ISI.get(siapa, ISI["warga2"])
	return isi[posmod(giliran, isi.size())]
