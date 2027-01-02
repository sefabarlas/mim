# TaskItem

Listelerdeki görev satırı: zaman solda, ad ortada, halka sağda.

- Alanlar: `ad`, `zaman`, `durum`, `geciken`, `tekrar`, `alt` ("2/5"), `oncelik`, `liste`, `ortak`, `kim`, `etiketler`.
- `ortak` liste adının önüne iki kişi simgesi koyar: görev öbür kişinin telefonunda da görünür. Ekran okuyucu “Ortak” der.
- `kim`: ortak işte kim yapacağı: “Sende”, “Ayşe”, “Ayşe aldı”, “Ayşe · henüz ulaşmadı”. Belli değilse yazmaz.
- Halka sağdadır, çünkü tek elle kullanırken başparmak oraya ulaşır.
- `zaman` verilmezse sütun hiç açılmaz (Gelen kutusu). Saatsiz görevlerin yalnız ilkinde "Saatsiz" yazar, sonrakilerde sütun boş kalır (`zaman: ""`).
- Uzun zaman iki satıra iner: "Bugün 18:30". Ekran okuyucu satırı zaman, ad, ayrıntı sırasıyla okur.
- Satır kart değildir ve çizgiyle ayrılmaz. Ad kesilmez, alt satıra iner.
- Alt bilgi sırası sabittir: tekrar, alt görev, öncelik, liste, kim, etiket. Olmayan bilgi yer tutmaz.
- Gecikende yalnız zaman `geciken` renginde ve kalındır.
- Sağa kaydırma tamamlar, sola kaydırma yarına alır. İkisinin de görev ayrıntısında buton karşılığı vardır.

**Flutter:** `GorevSatiri`; kaydırma `Dismissible`, onaysız ve `UndoBar` ile geri alınır.
