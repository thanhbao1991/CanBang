import Foundation

/// Toàn bộ chữ của app trong một thứ tiếng. Thêm câu mới là phải điền đủ mọi tiếng thì mới dịch được chương trình.
/// Bài thử giao diện dùng chung file này nên đừng cho nó phụ thuộc phần khác của app.
struct Chu {
    let ma: String           // mã thư mục .lproj
    let ten: String          // tên tiếng, viết bằng chính tiếng đó
    let nut: String          // chữ ngắn trên nút đổi tiếng
    let phay: Bool           // số lẻ viết bằng dấu phẩy
    /// Tên cạnh/góc theo đúng thứ tự của `Phia`: phải, trên phải, trên, trên trái, trái, dưới trái, dưới, dưới phải.
    let phia: [String]
    let nang: String         // %@ = tên cạnh/góc, câu đọc cho người không nhìn màn hình
    let nangNhe: String
    /// Chữ nằm ngay trên cạnh cần nâng. Mảng đứng xuống dòng ở mỗi khoảng trắng; tiếng không có khoảng trắng thì ở dấu |.
    let canhNay: String
    let canhNayNhe: String
    let gocNay: String
    let gocNayNhe: String
    let phang: String
    let thang: String
    let goiDung: String
    let goiNam: String
    let chinh: String
    let chinhMotLan: String
    let viSao: String
    let batDau: String
    let deSau: String
    let datYen: String
    let giuYen: String
    let xoay: String
    let xong: String
    let hong: String
    let lamLai: String
    let thoi: String
    let khongCamBien: String
    let ngonNgu: String
    let theoMay: String

    static let ds = [en, vi, es, pt, fr, de, it, ru, ja, ko, zh, id]

    static func tim(_ ma: String) -> Chu? { ds.first { $0.ma == ma } }

    static let en = Chu(
        ma: "en", ten: "English", nut: "EN", phay: false,
        phia: ["right edge", "top right corner", "top edge", "top left corner", "left edge", "bottom left corner", "bottom edge", "bottom right corner"],
        nang: "Lift the %@", nangNhe: "Lift the %@ a bit",
        canhNay: "Lift this edge", canhNayNhe: "Lift this edge a\u{00A0}bit",
        gocNay: "Lift this corner", gocNayNhe: "Lift this corner a\u{00A0}bit",
        phang: "It's level", thang: "It's straight",
        goiDung: "Stand the phone up for shelves, pictures", goiNam: "Lay the phone flat for tables",
        chinh: "Calibrate", chinhMotLan: "Calibrate once",
        viSao: "The camera bump tilts the phone a little. Lay it on a table, then tap Start.",
        batDau: "Start", deSau: "Later",
        datYen: "Leave the phone still on the table", giuYen: "Hold still",
        xoay: "Turn the phone half a turn, same spot",
        xong: "Calibrated", hong: "Not yet, the phone moved", lamLai: "Try again", thoi: "Cancel",
        khongCamBien: "This phone has no tilt sensor",
        ngonNgu: "Language", theoMay: "Same as iPhone")

    static let vi = Chu(
        ma: "vi", ten: "Tiếng Việt", nut: "VI", phay: true,
        phia: ["cạnh phải", "góc trên bên phải", "cạnh trên", "góc trên bên trái", "cạnh trái", "góc dưới bên trái", "cạnh dưới", "góc dưới bên phải"],
        nang: "Nâng %@", nangNhe: "Nâng nhẹ %@",
        canhNay: "Nâng cạnh này", canhNayNhe: "Nâng nhẹ cạnh này",
        gocNay: "Nâng góc này", gocNayNhe: "Nâng nhẹ góc này",
        phang: "Phẳng rồi", thang: "Thẳng rồi",
        goiDung: "Dựng máy lên để cân kệ, tranh", goiNam: "Đặt máy nằm để cân mặt bàn",
        chinh: "Chỉnh chuẩn", chinhMotLan: "Chỉnh một lần cho chuẩn",
        viSao: "Cụm camera sau lưng làm máy nằm hơi kênh. Đặt máy lên bàn rồi bấm Bắt đầu.",
        batDau: "Bắt đầu", deSau: "Để sau",
        datYen: "Đặt máy nằm yên trên bàn", giuYen: "Để yên một chút",
        xoay: "Xoay máy nửa vòng, giữ đúng chỗ cũ",
        xong: "Chỉnh xong", hong: "Chưa được, máy bị xê dịch", lamLai: "Làm lại", thoi: "Thôi",
        khongCamBien: "Máy này không có cảm biến nghiêng",
        ngonNgu: "Ngôn ngữ", theoMay: "Theo iPhone")

    static let es = Chu(
        ma: "es", ten: "Español", nut: "ES", phay: true,
        phia: ["el borde derecho", "la esquina superior derecha", "el borde superior", "la esquina superior izquierda",
               "el borde izquierdo", "la esquina inferior izquierda", "el borde inferior", "la esquina inferior derecha"],
        nang: "Levanta %@", nangNhe: "Levanta un poco %@",
        canhNay: "Levanta este borde", canhNayNhe: "Levanta un\u{00A0}poco este borde",
        gocNay: "Levanta esta esquina", gocNayNhe: "Levanta un\u{00A0}poco esta esquina",
        phang: "Está nivelado", thang: "Está recto",
        goiDung: "Pon el teléfono de pie para estantes y cuadros", goiNam: "Pon el teléfono plano para mesas",
        chinh: "Calibrar", chinhMotLan: "Calibra una vez",
        viSao: "El módulo de cámaras inclina un poco el teléfono. Ponlo sobre una mesa y toca Empezar.",
        batDau: "Empezar", deSau: "Más tarde",
        datYen: "Deja el teléfono quieto sobre la mesa", giuYen: "No lo muevas",
        xoay: "Gira el teléfono media vuelta en el mismo sitio",
        xong: "Calibrado", hong: "No ha funcionado: el teléfono se movió", lamLai: "Reintentar", thoi: "Cancelar",
        khongCamBien: "Este teléfono no tiene sensor de inclinación",
        ngonNgu: "Idioma", theoMay: "Igual que el iPhone")

    static let pt = Chu(
        ma: "pt-BR", ten: "Português", nut: "PT", phay: true,
        phia: ["a borda direita", "o canto superior direito", "a borda superior", "o canto superior esquerdo",
               "a borda esquerda", "o canto inferior esquerdo", "a borda inferior", "o canto inferior direito"],
        nang: "Levante %@", nangNhe: "Levante um pouco %@",
        canhNay: "Levante esta borda", canhNayNhe: "Levante um pouco esta borda",
        gocNay: "Levante este canto", gocNayNhe: "Levante um\u{00A0}pouco este canto",
        phang: "Está nivelado", thang: "Está reto",
        goiDung: "Coloque o celular em pé para prateleiras e quadros", goiNam: "Deite o celular para mesas",
        chinh: "Calibrar", chinhMotLan: "Calibre uma vez",
        viSao: "O módulo da câmera inclina um pouco o celular. Coloque-o sobre uma mesa e toque em Começar.",
        batDau: "Começar", deSau: "Depois",
        datYen: "Deixe o celular parado sobre a mesa", giuYen: "Não mexa",
        xoay: "Gire o celular meia volta no mesmo lugar",
        xong: "Calibrado", hong: "Não deu certo: o celular se moveu", lamLai: "Tentar de novo", thoi: "Cancelar",
        khongCamBien: "Este celular não tem sensor de inclinação",
        ngonNgu: "Idioma", theoMay: "Igual ao iPhone")

    static let fr = Chu(
        ma: "fr", ten: "Français", nut: "FR", phay: true,
        phia: ["le bord droit", "le coin supérieur droit", "le bord supérieur", "le coin supérieur gauche",
               "le bord gauche", "le coin inférieur gauche", "le bord inférieur", "le coin inférieur droit"],
        nang: "Relevez %@", nangNhe: "Relevez un peu %@",
        canhNay: "Relevez ce\u{00A0}bord", canhNayNhe: "Relevez un\u{00A0}peu ce\u{00A0}bord",
        gocNay: "Relevez ce\u{00A0}coin", gocNayNhe: "Relevez un\u{00A0}peu ce\u{00A0}coin",
        phang: "C'est de niveau", thang: "C'est droit",
        goiDung: "Mettez le téléphone debout pour les étagères et les cadres", goiNam: "Posez le téléphone à plat pour les tables",
        chinh: "Calibrer", chinhMotLan: "Calibrez une fois",
        viSao: "Le bloc caméra incline un peu le téléphone. Posez-le sur une table, puis touchez Commencer.",
        batDau: "Commencer", deSau: "Plus tard",
        datYen: "Laissez le téléphone immobile sur la table", giuYen: "Ne le bougez pas",
        xoay: "Tournez le téléphone d'un demi-tour, au même endroit",
        xong: "Calibré", hong: "Échec : le téléphone a bougé", lamLai: "Réessayer", thoi: "Annuler",
        khongCamBien: "Ce téléphone n'a pas de capteur d'inclinaison",
        ngonNgu: "Langue", theoMay: "Comme l'iPhone")

    static let de = Chu(
        ma: "de", ten: "Deutsch", nut: "DE", phay: true,
        phia: ["Rechte Kante", "Obere rechte Ecke", "Obere Kante", "Obere linke Ecke", "Linke Kante", "Untere linke Ecke", "Untere Kante", "Untere rechte Ecke"],
        nang: "%@ anheben", nangNhe: "%@ etwas anheben",
        canhNay: "Diese Kante anheben", canhNayNhe: "Diese Kante etwas anheben",
        gocNay: "Diese Ecke anheben", gocNayNhe: "Diese Ecke etwas anheben",
        phang: "Waagerecht", thang: "Gerade",
        goiDung: "Für Regale und Bilder aufrecht hinstellen", goiNam: "Für Tische flach hinlegen",
        chinh: "Kalibrieren", chinhMotLan: "Einmal kalibrieren",
        viSao: "Durch die Kamera liegt das iPhone leicht schräg. Leg es auf einen Tisch und tippe auf Start.",
        batDau: "Start", deSau: "Später",
        datYen: "Das iPhone ruhig auf dem Tisch liegen lassen", giuYen: "Kurz nicht bewegen",
        xoay: "Das iPhone an derselben Stelle um 180° drehen",
        xong: "Kalibriert", hong: "Hat nicht geklappt: Das iPhone wurde bewegt", lamLai: "Nochmal", thoi: "Abbrechen",
        khongCamBien: "Dieses iPhone hat keinen Neigungssensor",
        ngonNgu: "Sprache", theoMay: "Wie das iPhone")

    static let it = Chu(
        ma: "it", ten: "Italiano", nut: "IT", phay: true,
        phia: ["il bordo destro", "l'angolo in alto a destra", "il bordo superiore", "l'angolo in alto a sinistra",
               "il bordo sinistro", "l'angolo in basso a sinistra", "il bordo inferiore", "l'angolo in basso a destra"],
        nang: "Solleva %@", nangNhe: "Solleva un po' %@",
        canhNay: "Solleva questo bordo", canhNayNhe: "Solleva un\u{00A0}po' questo bordo",
        gocNay: "Solleva questo angolo", gocNayNhe: "Solleva un\u{00A0}po' questo angolo",
        phang: "È in piano", thang: "È dritto",
        goiDung: "Metti il telefono in piedi per mensole e quadri", goiNam: "Appoggia il telefono in piano per i tavoli",
        chinh: "Calibra", chinhMotLan: "Calibra una volta",
        viSao: "Il blocco fotocamere inclina un po' il telefono. Appoggialo su un tavolo e tocca Inizia.",
        batDau: "Inizia", deSau: "Più tardi",
        datYen: "Lascia il telefono fermo sul tavolo", giuYen: "Non muoverlo",
        xoay: "Ruota il telefono di mezzo giro nello stesso punto",
        xong: "Calibrato", hong: "Non riuscito: il telefono si è spostato", lamLai: "Riprova", thoi: "Annulla",
        khongCamBien: "Questo telefono non ha il sensore di inclinazione",
        ngonNgu: "Lingua", theoMay: "Come l'iPhone")

    static let ru = Chu(
        ma: "ru", ten: "Русский", nut: "RU", phay: true,
        phia: ["правый край", "правый верхний угол", "верхний край", "левый верхний угол", "левый край", "левый нижний угол", "нижний край", "правый нижний угол"],
        nang: "Поднимите %@", nangNhe: "Немного поднимите %@",
        canhNay: "Поднять этот край", canhNayNhe: "Чуть поднять этот край",
        gocNay: "Поднять этот угол", gocNayNhe: "Чуть поднять этот угол",
        phang: "Ровно", thang: "Ровно",
        goiDung: "Для полок и картин поставьте телефон на ребро", goiNam: "Для стола положите телефон плашмя",
        chinh: "Калибровка", chinhMotLan: "Откалибруйте один раз",
        viSao: "Из-за блока камер телефон лежит чуть наклонно. Положите его на стол и нажмите «Начать».",
        batDau: "Начать", deSau: "Позже",
        datYen: "Не трогайте телефон, пусть лежит на столе", giuYen: "Не двигайте телефон",
        xoay: "Поверните телефон на пол-оборота на том же месте",
        xong: "Готово", hong: "Не получилось: телефон сдвинулся", lamLai: "Ещё раз", thoi: "Отмена",
        khongCamBien: "В этом телефоне нет датчика наклона",
        ngonNgu: "Язык", theoMay: "Как в iPhone")

    static let ja = Chu(
        ma: "ja", ten: "日本語", nut: "JA", phay: false,
        phia: ["右の辺", "右上の角", "上の辺", "左上の角", "左の辺", "左下の角", "下の辺", "右下の角"],
        nang: "%@を上げてください", nangNhe: "%@を少し上げてください",
        canhNay: "この辺を|上げる", canhNayNhe: "この辺を|少し|上げる",
        gocNay: "この角を|上げる", gocNayNhe: "この角を|少し上げる",
        phang: "水平です", thang: "まっすぐです",
        goiDung: "棚や額縁は、iPhoneを立てて測ります", goiNam: "テーブルは、iPhoneを寝かせて測ります",
        chinh: "補正", chinhMotLan: "最初に一度だけ補正",
        viSao: "カメラの出っ張りで、iPhoneが少し傾きます。テーブルに置いて「開始」を押してください。",
        batDau: "開始", deSau: "あとで",
        datYen: "テーブルに置いたまま、\n動かさないでください", giuYen: "そのままお待ちください",
        xoay: "同じ場所で、iPhoneを半回転させてください",
        xong: "補正しました", hong: "うまくいきませんでした。iPhoneが動いたようです", lamLai: "やり直す", thoi: "キャンセル",
        khongCamBien: "このiPhoneには傾きセンサーがありません",
        ngonNgu: "言語", theoMay: "iPhoneと同じ")

    static let ko = Chu(
        ma: "ko", ten: "한국어", nut: "KO", phay: false,
        phia: ["오른쪽 가장자리를", "오른쪽 위 모서리를", "위쪽 가장자리를", "왼쪽 위 모서리를", "왼쪽 가장자리를", "왼쪽 아래 모서리를", "아래쪽 가장자리를", "오른쪽 아래 모서리를"],
        nang: "%@ 올리세요", nangNhe: "%@ 조금 올리세요",
        canhNay: "이쪽을 올리세요", canhNayNhe: "이쪽을 조금 올리세요",
        gocNay: "이 모서리를 올리세요", gocNayNhe: "이 모서리를 조금 올리세요",
        phang: "수평입니다", thang: "수평입니다",
        goiDung: "선반과 액자는 휴대폰을 세워서 재세요", goiNam: "테이블은 휴대폰을 눕혀서 재세요",
        chinh: "보정", chinhMotLan: "처음 한 번만 보정",
        viSao: "카메라가 튀어나와 휴대폰이 조금 기울어집니다. 테이블에 놓고 시작을 누르세요.",
        batDau: "시작", deSau: "나중에",
        datYen: "휴대폰을 테이블에 가만히 두세요", giuYen: "잠시 그대로 두세요",
        xoay: "같은 자리에서 휴대폰을 반 바퀴 돌리세요",
        xong: "보정 완료", hong: "실패했습니다. 휴대폰이 움직였습니다", lamLai: "다시 하기", thoi: "취소",
        khongCamBien: "이 휴대폰에는 기울기 센서가 없습니다",
        ngonNgu: "언어", theoMay: "iPhone과 같게")

    static let zh = Chu(
        ma: "zh-Hant", ten: "繁體中文", nut: "中文", phay: false,
        phia: ["右邊", "右上角", "上邊", "左上角", "左邊", "左下角", "下邊", "右下角"],
        nang: "抬高%@", nangNhe: "稍微抬高%@",
        canhNay: "抬高|這邊", canhNayNhe: "稍微|抬高|這邊",
        gocNay: "抬高|這\u{2060}個\u{2060}角", gocNayNhe: "稍微抬高|這\u{2060}個\u{2060}角",
        phang: "水平了", thang: "擺正了",
        goiDung: "量層架、相框時，把手機立起來", goiNam: "量桌面時，把手機平放",
        chinh: "校準", chinhMotLan: "先校準一次",
        viSao: "相機凸起會讓手機稍微傾斜。把手機放在桌上，再點「開始」。",
        batDau: "開始", deSau: "稍後",
        datYen: "讓手機平放在桌上別動", giuYen: "先別動，稍等一下",
        xoay: "在原位把手機轉半圈",
        xong: "校準完成", hong: "沒有成功，手機移動了", lamLai: "重試", thoi: "取消",
        khongCamBien: "這支手機沒有傾斜感測器",
        ngonNgu: "語言", theoMay: "與 iPhone 相同")

    static let id = Chu(
        ma: "id", ten: "Bahasa Indonesia", nut: "ID", phay: true,
        phia: ["sisi kanan", "sudut kanan atas", "sisi atas", "sudut kiri atas", "sisi kiri", "sudut kiri bawah", "sisi bawah", "sudut kanan bawah"],
        nang: "Angkat %@", nangNhe: "Angkat sedikit %@",
        canhNay: "Angkat sisi ini", canhNayNhe: "Angkat sedikit sisi ini",
        gocNay: "Angkat sudut ini", gocNayNhe: "Angkat sedikit sudut ini",
        phang: "Sudah rata", thang: "Sudah lurus",
        goiDung: "Dirikan ponsel untuk rak dan bingkai foto", goiNam: "Baringkan ponsel untuk meja",
        chinh: "Kalibrasi", chinhMotLan: "Kalibrasi sekali saja",
        viSao: "Tonjolan kamera membuat ponsel agak miring. Taruh di meja, lalu ketuk Mulai.",
        batDau: "Mulai", deSau: "Nanti",
        datYen: "Biarkan ponsel diam di meja", giuYen: "Tunggu, jangan digerakkan",
        xoay: "Putar ponsel setengah putaran di tempat yang sama",
        xong: "Selesai dikalibrasi", hong: "Belum berhasil, ponsel bergeser", lamLai: "Coba lagi", thoi: "Batal",
        khongCamBien: "Ponsel ini tidak punya sensor kemiringan",
        ngonNgu: "Bahasa", theoMay: "Sama dengan iPhone")
}
