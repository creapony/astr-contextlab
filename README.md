# ASTR ContextLab

**Windows 10/11 Sağ Tık Menüsü & Shell Eklenti Yöneticisi** — *by Ahmet Seval*  
**Windows 10/11 Context Menu & Shell Extension Manager** — *Zero dependencies, 100% Free, TR/EN, Portable PowerShell WPF*

---

## Hızlı Çalıştırma (Tek Komut / One-Liner)

PowerShell'i (**Yönetici / Administrator** önerilir) açın ve tek satırla çalıştırın:

```powershell
irm "https://raw.githubusercontent.com/creapony/astr-contextlab/main/contextlab.ps1" | iex
```

> Standart kullanıcı modunda da açılır (`HKCU` eklentileri, Klasik/Modern menü geçişi, `SendTo` ve `COM` bloklama çalışır). `HKLM` statik komutları ve `ShellNew` yönetimi için Yönetici yetkisi gerekir.

---

## Öne Çıkan Özellikler / Key Features

| Modül | Özellikler |
| :--- | :--- |
| **3 Katmanlı .NET Tarama Motoru** | `shell` (Statik), `shellex` (COM DLL) ve `MSIX` (Windows 11 Modern) katmanlarını `<100 ms` içinde tarar; `DelegateExecute`, `SettingsURI`, `PATH` ve `{GUID}` adlarını otomatik çözümler. |
| **Silmeden Pasife Alma (Non-Destructive)** | Girdileri silmez: statik komutlarda `LegacyDisable`, COM/MSIX eklentilerinde `Shell Extensions\Blocked` anahtarını kullanır. |
| **Basit Mod & Uzman Modu** | İlk kez kullananlar için sade arayüz + canlı **"Ne İşe Yarar?"** bilgi kartı, risk rozetleri (`Güvenli` / `Dikkat` / `Sistem Kritik`) ve kritik sistem kalkanı. |
| **Hızlı Temizlik & Donma Testi** | Hedef dosyası silinmiş kırık/hayalet girdileri tek tıkla kapatır; Explorer donmalarını teşhis etmek için 3. parti COM eklentilerini geçici izole eder. |
| **Windows 11 & Hazır Araçlar** | Tek tık Klasik ↔ Modern menü geçişi, basamaklı **`ASTR Araçları >`** alt menüsü (`Take Ownership [Shift + Sistem Korumalı]`, `SHA256 Doğrula`, `Terminalde Aç`, `Yolu Kopyala`), temiz **`SendTo`** ve 2 seviyeli **`ShellNew`** (`ProgID` dahil) yöneticisi. |
| **Kendi Kısayolunu Ekle** | Otomatik parametre (`%1` / `%V`), tek tık hazır şablonlar (`Not Defteri`, `VS Code`, `PowerShell`, `Hesap Makinesi`) ve canlı sağ tık önizlemesi. |
| **Tam Kapsamlı Undo & Profil Yedekleme** | Tüm sekmelerdeki işlemler `%APPDATA%\ASTR_ContextLab\undo_log.json` içine atomik kaydedilir; tek tık **Son İşlemi Geri Al**, **Her Şeyi İlk Haline Döndür** ve `.json` profil yedekle/yükle. |
| **Güvenli Masaüstü Yenileme** | `explorer.exe` yenilenirken açık Dosya Gezgini pencerelerini kaydedip geri açar. |

---

## Güvenlik ve Risk Sınıflandırması

- **SAFE (Güvenli):** Tarama, filtreleme, derin dijital imza doğrulama (`Authenticode`), profil dışa aktarma.
- **REVERSIBLE (Geri Alınabilir):** Sağ tık pasife alma (`LegacyDisable` / `Blocked`), `Shift` gizleme (`Extended`), Klasik/Modern menü geçişi, `SendTo` taşıma, `ShellNew` yeniden adlandırma, hazır eklentiler ve özel kısayollar. Tamamı JSON Undo Stack ile tek tıkla geri alınabilir.
- **ADVANCED (İleri Seviye):** `HKLM` statik Windows komutlarını kapatma (kritik öğelerde onay kalkanı devreye girer).
- **DESTRUCTIVE:** Bu araç hiçbir kayıt defteri anahtarını veya kullanıcı dosyasını kalıcı olarak silmez.

---

## Klavye Kısayolları & Arayüz

- `Ctrl + F`: Arama kutusuna odaklan
- `F5`: Kayıt Defterini yeniden tara
- `Esc`: Arama filtresini temizle
- `Ctrl + Fare Tekerleği`: Arayüz yakınlaştırma (`75%` – `145%`)
- `Çift Tıklama`: Seçili satır için hızlı detay ve aksiyon penceresi

---

## Gereksinimler

- Windows 10 veya Windows 11 (x64 / ARM64)
- Windows PowerShell 5.1+ veya PowerShell 7+ (yerleşik `.NET Framework` / WPF)
- Sıfır harici bağımlılık

---

## Lisans

[MIT License](LICENSE) — Copyright (c) 2026 Ahmet Seval
