import SwiftUI
import WidgetKit

/// Uygulamanın yazı tipi; ağırlık değişken eksenden gelir.
private func onest(_ boy: CGFloat, _ kalinlik: Font.Weight, _ tur: Font.TextStyle) -> Font {
  .custom("Onest", size: boy, relativeTo: tur).weight(kalinlik)
}

struct BugunGorunumu: View {
  let giris: WidgetGirisi
  @Environment(\.widgetFamily) private var boy

  var body: some View {
    switch boy {
    case .accessoryRectangular:
      KilitGorunumu(yazi: kilitYazisi(giris.kare, gizli: giris.gizli))
    case .systemSmall:
      // Küçük boyda iPhone tek dokunma yeri verir; o da yazma alanını açar.
      AnaEkranGorunumu(kare: giris.kare, kucuk: true)
        .widgetURL(Istek.adres(Istek.yaz))
        .containerBackground(Color("zeminYukseltilmis"), for: .widget)
    default:
      AnaEkranGorunumu(kare: giris.kare, kucuk: false, ses: giris.ses)
        .widgetURL(Istek.adres(giris.kare == nil ? Istek.yaz : Istek.bugun))
        .containerBackground(Color("zeminYukseltilmis"), for: .widget)
    }
  }
}

/// `HomeWidget` bileşeni, orta ve küçük boy.
struct AnaEkranGorunumu: View {
  let kare: WidgetKaresi?
  let kucuk: Bool
  var ses = false

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      baslik
      if let kare, !kare.isler.isEmpty {
        // Büyük yazıda sığan kadar iş görünür.
        ViewThatFits(in: .vertical) {
          ForEach((1...(kucuk ? 2 : 3)).reversed(), id: \.self) { sayi in
            isler(kare.isler.prefix(sayi))
          }
        }
      } else {
        Text(kare == nil ? Metin.ozetYok : Metin.isYok)
          .font(onest(15, .semibold, .subheadline))
          .foregroundStyle(Color("metinIkincil"))
          .padding(.horizontal, 16)
          .padding(.vertical, 4)
      }
    }
    .padding(.top, 12)
    .padding(.bottom, 8)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
  }

  private var baslik: some View {
    HStack(spacing: 8) {
      VStack(alignment: .leading, spacing: 0) {
        Text(Metin.bugun)
          .font(onest(18, .bold, .headline))
          .foregroundStyle(Color("metin"))
        if let alt = kucuk ? kare?.kisaAlt : kare?.alt, !alt.isEmpty {
          Text(alt)
            .font(onest(12, .regular, .caption))
            .foregroundStyle(Color("metinIkincil"))
        }
      }
      .lineLimit(1)
      .minimumScaleFactor(0.8)
      Spacer(minLength: 0)
      if kucuk {
        ArtiDugmesi()
      } else if let yaz = Istek.adres(Istek.yaz), let sesle = Istek.adres(Istek.sesle) {
        if ses { Link(destination: sesle) { SesDugmesi() } }
        Link(destination: yaz) { ArtiDugmesi() }
      }
    }
    .padding(.leading, 16)
    .padding(.trailing, 12)
  }

  private func isler(_ isler: ArraySlice<WidgetIsi>) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      ForEach(isler, id: \.kimlik) { i in
        // Tuvaldeki aralık; dar telefonda üç iş sığsın diye kısalır.
        if i != isler.first { Spacer(minLength: 0).frame(maxHeight: 4) }
        if !kucuk, let adres = Istek.adres(Istek.gorev(i.kimlik)) {
          Link(destination: adres) { satir(i) }
        } else {
          satir(i)
        }
      }
    }
  }

  private func satir(_ i: WidgetIsi) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 8) {
      if !kucuk {
        // Büyük yazıda da adlar alt alta başlasın diye en az bir saatlik yer.
        ZStack(alignment: .leading) {
          Text("00:00").hidden()
          Text(i.zaman)
            .fontWeight(i.geciken ? .semibold : .medium)
            .foregroundStyle(Color(i.geciken ? "geciken" : "metinIkincil"))
            .accessibilityLabel(i.geciken ? "\(i.zaman), geciken" : i.zaman)
        }
        .monospacedDigit()
        .lineLimit(1)
        .fixedSize()
        .frame(minWidth: 46, alignment: .leading)
      }
      Text(i.ad)
        .foregroundStyle(Color("metin"))
        .lineLimit(kucuk ? 2 : 1)
        .privacySensitive()
    }
    .font(onest(15, .semibold, .subheadline))
    .padding(.horizontal, 16)
    .padding(.vertical, 4)
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

/// 44'lük ekleme düğmesi.
struct ArtiDugmesi: View {
  @Environment(\.widgetRenderingMode) private var cizim

  var body: some View {
    Arti()
      .stroke(Color("markaUstu"), style: StrokeStyle(lineWidth: 1.75, lineCap: .round))
      .frame(width: 24, height: 24)
      .frame(width: 44, height: 44)
      // iPhone widget'ı tek renge boyarsa artı, daireyle bir olup kaybolmasın.
      .background(Color("marka").opacity(cizim == .fullColor ? 1 : 0.25), in: Circle())
      .accessibilityLabel(Metin.gorevEkle)
  }
}

/// Artının solundaki 44'lük mikrofon.
struct SesDugmesi: View {
  @Environment(\.widgetRenderingMode) private var cizim

  var body: some View {
    Mikrofon()
      .stroke(
        Color("metin"), style: StrokeStyle(lineWidth: 1.75, lineCap: .round, lineJoin: .round)
      )
      .frame(width: 24, height: 24)
      .frame(width: 44, height: 44)
      .background(Color("zeminIkincil").opacity(cizim == .fullColor ? 1 : 0.25), in: Circle())
      .accessibilityLabel(Metin.sesleEkle)
  }
}

/// `design/kaynak/ikonlar/mic.svg`.
struct Mikrofon: Shape {
  func path(in kutu: CGRect) -> Path {
    var yol = Path()
    yol.move(to: CGPoint(x: 12, y: 19))
    yol.addLine(to: CGPoint(x: 12, y: 22))
    yol.move(to: CGPoint(x: 19, y: 10))
    yol.addLine(to: CGPoint(x: 19, y: 12))
    yol.addArc(
      center: CGPoint(x: 12, y: 12), radius: 7, startAngle: .zero, endAngle: .degrees(180),
      clockwise: false)
    yol.addLine(to: CGPoint(x: 5, y: 10))
    yol.addRoundedRect(
      in: CGRect(x: 9, y: 2, width: 6, height: 13), cornerSize: CGSize(width: 3, height: 3))
    return yol.applying(
      CGAffineTransform(translationX: kutu.minX, y: kutu.minY)
        .scaledBy(x: kutu.width / 24, y: kutu.height / 24))
  }
}

/// `design/kaynak/ikonlar/plus.svg`.
struct Arti: Shape {
  func path(in kutu: CGRect) -> Path {
    let p = kutu.width * 5 / 24
    var yol = Path()
    yol.move(to: CGPoint(x: kutu.minX + p, y: kutu.midY))
    yol.addLine(to: CGPoint(x: kutu.maxX - p, y: kutu.midY))
    yol.move(to: CGPoint(x: kutu.midX, y: kutu.minY + p))
    yol.addLine(to: CGPoint(x: kutu.midX, y: kutu.maxY - p))
    return yol
  }
}

/// Kilit ekranındaki dikdörtgen: sıradaki iş.
struct KilitGorunumu: View {
  let yazi: KilitYazisi

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(yazi.ust).font(onest(14, .semibold, .footnote)).monospacedDigit()
      Text(yazi.alt).font(onest(14, .regular, .footnote)).privacySensitive()
    }
    .lineLimit(1)
    .padding(.horizontal, 14)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background { AccessoryWidgetBackground().clipShape(RoundedRectangle(cornerRadius: 16)) }
    .widgetURL(Istek.adres(yazi.istek))
    .containerBackground(.clear, for: .widget)
  }
}

struct GorevEkleGorunumu: View {
  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      Arti()
        .stroke(.primary, style: StrokeStyle(lineWidth: 2, lineCap: .round))
        .frame(width: 28, height: 28)
        .widgetAccentable()
    }
    .accessibilityElement()
    .accessibilityLabel(Metin.gorevEkle)
    .widgetURL(Istek.adres(Istek.yaz))
    .containerBackground(.clear, for: .widget)
  }
}
