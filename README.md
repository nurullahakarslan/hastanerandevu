# MediBook - Akıllı Hastane Randevu Sistemi

**👨‍💻 Geliştirici Bilgileri**
- **Ad Soyad:** Nurullah Akarslan
- **Öğrenci Numarası:** 22080410011
- **Bölüm:** Bilgisayar Mühendisliği
- **Üniversite:** Bitlis Eren Üniversitesi

MediBook, özel bir hastane için geliştirilmiş 6 adımlı akıllı bir randevu sistemi uygulamasıdır. Flutter framework'ü kullanılarak, Provider state management mimarisiyle modern, esnek ve dinamik bir yapıda tasarlanmıştır.

## 📌 Özellikler
- **6 Adımlı Form Yapısı:** Kişisel veriler, Sigorta/Sağlık, Bölüm/Doktor, Tarih/Saat Seçimi, Ek Hizmetler, Onay Özeti.
- **Dinamik ve Akıllı Formlar:** Seçime bağlı ekrana gelen alanlar (Conditional fields - örn: Sadece sigortası "Özel" olanlara acılan firma inputu).
- **İç içe Açılır Menüler (Cascading Dropdowns):** Şehir -> Hastane -> Bölüm alt alta veri temizlemeli kaskat mimari.
- **Algoritmik Validasyonlar:** TC Kimlik için Luhn algoritması, e-posta regex testleri, kompleks telefon numarası maskeleme.
- **SharedPreferences Draft:** Sayfalar arası state'in korunması ve "Next/Back" butonlarıyla tam uyumlu çalışan Provider mimarisi.
- **Canlı Date & Time Picker:** Hafta sonları devre dışı bırakılmış takvim yapısı ve 30'ar dakikalık saat seçim slotları.

## 📷 Ekran Görüntüleri
*(Bu kısma uygulamanın canlı testlerinde çekilen ekran görüntüleri gelecektir)*

> ![Ana Sayfa](https://via.placeholder.com/150)
> ![Doktor Seçimi](https://via.placeholder.com/150)
> ![Özet ve Onay](https://via.placeholder.com/150)

---

## 🤖 Kullanılan AI Asistanı ve Süreç
Bu proje geliştirilirken Google Deepmind'ın **Antigravity AI (Gemini 2.5 tabanlı bir ajan)** asistanı kullanılmıştır.

### 💬 Geliştirme Sırasında Kullanılan 5 Örnek İstem (Prompt)
1. *"Biz flutter ile 6 adımlı bir hastane randevu sistemi yapacağız. State Provider ile global çalışmalı ve veriler draft olarak SharedPreferences'a kaydedilmeli."*
2. *"Adım 1 için Ad, Soyad, TC Kimlik (Luhn ile özel olarak validate edilecek), 0(5XX) maskesi ile telefon giriş alanlarını kodlar mısın?"*
3. *"Adım 3 için Şehir -> Hastane -> Bölüm -> Doktor seçeneklerinin olduğu, üst kategori değişince alt kategorilerin sıfırlandığı (Cascading) dropdown yapılarını yazar mısın?"*
4. *"Android emülatörde 'requested internal only, but not enough space' hatası alıyorum, nasıl çözebilirim?"*
5. *"Şimdi arayüzü biraz daha görsel olarak güzelleştirebilir misin, daha premium ve M3 uyumlu modern bir tema uygular mısın?"*

## 🛠 Teknik Kurulum Şartı Gereksinimleri
Maestro AI tarafından test edilebilmesi adına sistem 32 statik ve dinamik **ValueKey** içerir ve başarılı bir şekilde çalışır. Uygulamanın Android tanımlayıcısı (`applicationId`) tamamen sınıf gereksinimleri olan `com.bmu1422.medibook` olarak ayarlanmıştır.
