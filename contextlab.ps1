# VERSION: 3.3
<#
.SYNOPSIS
    ASTR ContextLab v3.3 - Ahmet Seval imzali Windows 10/11 Sag Tik & Shell Yoneticisi.
.DESCRIPTION
    Tek dosya, sifir dis bagimlilik, %100 Ucretsiz, TR/EN, Windows PowerShell 5.1+ & 7 uyumlu WPF arayuzu.
    - .NET Registry Hizli Motor (<1 sn), DelegateExecute/SettingsURI/PATH/GUID cozumleyici, bos MSIX DLL filtresi
    - Basit Mod / Uzman Modu, Canli "Ne Ise Yarar?" Karti, Risk Rozetleri & Acemi Guvenlik Kalkani
    - Satira cift tiklayinca Aninda Detay & Aksiyon Penceresi, koyu tema secim stili, canli sayac & arama temizleyici
    - 2 seviyeli ShellNew (ProgID dahil) & temiz SendTo yoneticisi, "ASTR Araclari" basamakli alt menu
    - Tum sekmelerden erisilen kalici "Masaustunu Yenile" butonu & tam kapsamli Atomik JSON Undo Stack
.NOTES
    Author : Ahmet Seval (ASTR ContextLab v3.3)
    Repo   : https://github.com/creapony/astr-contextlab
    Format : Saf 7-bit ASCII / UTF-8 (BOM'suz) & irm | iex (Tek Komut) Uyumlu
#>

# ==============================================================================
# 0. OMNI CRASH-LOG & ADIM ADIM ACILIS IZLEYICI (STARTUP TELEMETRY)
# ==============================================================================
$script:DiagDataDir    = Join-Path $env:APPDATA "ASTR_ContextLab"
$script:TraceLogFile   = Join-Path $script:DiagDataDir "startup_trace.log"
$script:CrashLogFile   = Join-Path $script:DiagDataDir "crash.log"
$script:DeskCrashFile  = Join-Path ([Environment]::GetFolderPath('Desktop')) "ASTR_ContextLab_CRASH.log"
$script:CurrentStage   = "[0/9] Baslatiliyor"
$script:DiagUtf8NoBom  = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $script:DiagDataDir)) { New-Item -Path $script:DiagDataDir -ItemType Directory -Force | Out-Null }
[System.IO.File]::WriteAllText($script:TraceLogFile, "=== ASTR ContextLab v3.3 Startup Trace ($(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')) ===`r`nPS: $($PSVersionTable.PSVersion) | OS: $([Environment]::OSVersion.VersionString) | STA: $([System.Threading.Thread]::CurrentThread.GetApartmentState()) | Path: $PSCommandPath`r`n", $script:DiagUtf8NoBom)

function Set-Trace([string]$Msg) {
    $script:CurrentStage = $Msg
    $line = "[$(Get-Date -Format 'HH:mm:ss.fff')] $Msg`r`n"
    try { [System.IO.File]::AppendAllText($script:TraceLogFile, $line, $script:DiagUtf8NoBom) } catch {}
}

function Write-CrashReport($ErrObj, [string]$Stage) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("============================================================")
    [void]$sb.AppendLine("ASTR ContextLab v3.3 CRASH REPORT")
    [void]$sb.AppendLine("Zaman      : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
    [void]$sb.AppendLine("Asama      : $Stage")
    [void]$sb.AppendLine("PowerShell : $($PSVersionTable.PSVersion) ($($PSVersionTable.PSEdition))")
    [void]$sb.AppendLine("Apartment  : $([System.Threading.Thread]::CurrentThread.GetApartmentState())")
    [void]$sb.AppendLine("Script     : $PSCommandPath")
    [void]$sb.AppendLine("============================================================")

    $ex = $null
    if ($ErrObj -is [System.Management.Automation.ErrorRecord]) {
        $ex = $ErrObj.Exception
        [void]$sb.AppendLine("Hata Mesaji: $($ErrObj.Exception.Message)")
        if ($ErrObj.InvocationInfo) {
            [void]$sb.AppendLine("Satir No   : $($ErrObj.InvocationInfo.ScriptLineNumber) (Kolon: $($ErrObj.InvocationInfo.OffsetInLine))")
            [void]$sb.AppendLine("Hatali Kod : $($ErrObj.InvocationInfo.Line.Trim())")
        }
        if ($ErrObj.ScriptStackTrace) {
            [void]$sb.AppendLine("PS Stack   :`r`n$($ErrObj.ScriptStackTrace)")
        }
    } elseif ($ErrObj -is [System.Exception]) {
        $ex = $ErrObj
        [void]$sb.AppendLine("Hata Mesaji: $($ex.Message)")
    } else {
        [void]$sb.AppendLine("Hata Detay : $ErrObj")
    }

    $depth = 0
    while ($ex -ne $null -and $depth -lt 8) {
        [void]$sb.AppendLine("--- Exception [$depth]: $($ex.GetType().FullName) ---")
        [void]$sb.AppendLine("Message: $($ex.Message)")
        if ($ex.StackTrace) { [void]$sb.AppendLine("Stack  : $($ex.StackTrace)") }
        $ex = $ex.InnerException
        $depth++
    }

    $report = $sb.ToString()
    try { [System.IO.File]::WriteAllText($script:CrashLogFile, $report, $script:DiagUtf8NoBom) } catch {}
    try { [System.IO.File]::WriteAllText($script:DeskCrashFile, $report, $script:DiagUtf8NoBom) } catch {}
    try { [System.IO.File]::AppendAllText($script:TraceLogFile, "`r`n[CRASH] $Stage`r`n$report", $script:DiagUtf8NoBom) } catch {}

    Write-Host "`n$report" -ForegroundColor Red
    Write-Host "Crash log kaydedildi: $script:DeskCrashFile" -ForegroundColor Yellow

    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
        $shortMsg = "ASTR ContextLab v3.3 acilirken hata olustu!`n`nAsama: $Stage`n`nDetayli rapor Masaustune kaydedildi:`n$script:DeskCrashFile`n`nIlk Hata: $(if($ErrObj -is [System.Management.Automation.ErrorRecord]){$ErrObj.Exception.Message}else{$ErrObj})"
        [System.Windows.Forms.MessageBox]::Show($shortMsg, "ASTR ContextLab - Crash Teshis", "OK", "Error") | Out-Null
    } catch {}
}

Set-Trace "[1/9] Crash-Log zirhi aktif. Baslangic kontrolleri yapiliyor..."

try {
$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

# STA kontrolu (yalnizca dosya olarak baslatildiysa STA yeniden baslatir; irm|iex akisini bozmaz)
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA' -and $PSCommandPath -and (Test-Path $PSCommandPath)) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName  = (Get-Process -Id $PID).Path
    $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -File `"$PSCommandPath`""
    [System.Diagnostics.Process]::Start($psi) | Out-Null
    exit
}

$identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
$script:IsAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$script:Lang = "TR"

Set-Trace "[2/9] WPF ve WinForms kutuphaneleri yukleniyor..."
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

# ==============================================================================
Set-Trace "[3/9] Gomulu C# (AstrCtxNative) derleniyor..."
# 1. GOMULU C# (SHLoadIndirectString + DWM Dark Title Bar)
# ==============================================================================
if (-not ([System.Management.Automation.PSTypeName]'AstrCtxNative').Type) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;

public static class AstrCtxNative {
    [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)]
    private static extern int SHLoadIndirectString(string pszSource, StringBuilder pszOutBuf, uint cchOutBuf, IntPtr ppvReserved);

    [DllImport("dwmapi.dll", PreserveSig = true)]
    public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int attrValue, int attrSize);

    public static string ResolveIndirectString(string input) {
        if (string.IsNullOrWhiteSpace(input) || !input.StartsWith("@")) return input;
        var sb = new StringBuilder(512);
        int hr = SHLoadIndirectString(input, sb, (uint)sb.Capacity, IntPtr.Zero);
        return (hr == 0 && sb.Length > 0) ? sb.ToString() : input;
    }
}
"@ -ErrorAction SilentlyContinue
}

# ==============================================================================
# 2. YOLLAR, UTF-8 BOM'SUZ YARDIMCILAR & TAM TR/EN SOZLUK
# ==============================================================================
$script:DataDir        = Join-Path $env:APPDATA "ASTR_ContextLab"
$script:UndoFile       = Join-Path $script:DataDir "undo_log.json"
$script:SendToDir      = Join-Path $env:APPDATA "Microsoft\Windows\SendTo"
$script:SendToDisDir   = Join-Path $script:DataDir "SendTo_Disabled"
$script:Utf8NoBom      = New-Object System.Text.UTF8Encoding($false)
$script:BlockedKey     = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked"
$script:ClassicKey     = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"
$script:AllItems       = New-Object System.Collections.ObjectModel.ObservableCollection[PSObject]
$script:UndoItems      = New-Object System.Collections.ObjectModel.ObservableCollection[PSObject]
$script:PendingRestart = $false
$script:QuickFilter    = "All"
$script:ThemeMode      = "Turkey"
$script:ZoomLevel      = 1.0
$script:LogCollapsed   = $false
$script:CancelScan     = $false
$script:ExpertMode     = $false
$script:PresetSnap     = $null
$script:SuppressCombo  = $false

if (-not (Test-Path $script:DataDir)) { New-Item -Path $script:DataDir -ItemType Directory -Force | Out-Null }

function Unesc([string]$s) { [System.Text.RegularExpressions.Regex]::Unescape($s) }

Set-Trace "[4/9] Dil sozlugu (TR/EN) hazirlaniyor..."
$script:Dict = @{
    TR = @{
        WinTitle       = Unesc("ASTR ContextLab v3.3 - Sa\u011f T\u0131k & Men\u00fc Y\u00f6neticisi - Ahmet Seval")
        Subtitle       = Unesc("Sa\u011f T\u0131k Men\u00fcs\u00fcn\u00fc H\u0131zland\u0131r, Sadele\u015ftir ve \u00d6zelle\u015ftir")
        Free           = Unesc("100% \u00dccretsiz")
        AdminOn        = Unesc("Y\u00f6netici: A\u00c7IK")
        AdminOff       = Unesc("Standart Kullan\u0131c\u0131")
        ModeSimple     = Unesc("Mod: Basit (\u00d6nerilen)")
        ModeExpert     = "Mod: Uzman (Teknik)"
        NavScanner     = Unesc("\ud83d\udd0d  Sa\u011f T\u0131k Men\u00fcs\u00fc")
        NavPresets     = Unesc("\u26a1  H\u0131zl\u0131 Ara\u00e7lar & Win11")
        NavCustom      = Unesc("\u2795  Kendi K\u0131sayolunu Ekle")
        NavUndo        = Unesc("\u21a9  Geri Al & Yedekle")
        HdrTitle       = Unesc("Sa\u011f T\u0131k Men\u00fc Taray\u0131c\u0131s\u0131")
        BtnQuickClean  = Unesc("\u2728 H\u0131zl\u0131 Temizlik")
        BtnIsolate     = Unesc("Donma Testi (3. Parti)")
        BtnRescan      = "Yenile (F5)"
        BtnExplorer    = Unesc("Masa\u00fcst\u00fcn\u00fc Yenile")
        BtnExplorerPnd = Unesc("\u26a0 Uygula (Masa\u00fcst\u00fcn\u00fc Yenile)")
        KpiTotal       = Unesc("TOPLAM \u00d6\u011eE")
        KpiCom         = Unesc("EKLENT\u0130 (DLL/APP)")
        KpiThird       = Unesc("3. PART\u0130 PROGRAM")
        KpiBroken      = Unesc("KIRIK (DOSYA YOK)")
        KpiDisabled    = Unesc("KAPALI (PAS\u0130F)")
        SearchPh       = Unesc("Men\u00fc veya program ara... (Ctrl+F)")
        ExtPh          = ".zip"
        ShownFmt       = Unesc("G\u00f6sterilen: {0} / {1}")
        FltAll         = Unesc("T\u00fcm\u00fc")
        Flt3rd         = Unesc("3. Parti")
        FltCom         = "Eklentiler"
        FltBroken      = Unesc("K\u0131r\u0131k")
        FltDis         = Unesc("Kapal\u0131lar")
        CtxAll         = Unesc("T\u00fcm\u00fc")
        CtxFile        = "Dosya (*)"
        CtxFolder      = Unesc("Klas\u00f6r")
        CtxFolderBg    = Unesc("Klas\u00f6r \u0130\u00e7i")
        CtxDesktop     = Unesc("Masa\u00fcst\u00fc")
        CtxDrive       = Unesc("S\u00fcr\u00fcc\u00fc")
        CtxModern      = "Win11 Modern"
        BtnBatchDis    = Unesc("Se\u00e7ilileri Kapat")
        BtnBatchEn     = Unesc("Se\u00e7ilileri A\u00e7")
        ColStatus      = "Aktif"
        ColName        = Unesc("Men\u00fc Ad\u0131")
        ColContext     = Unesc("Nerede G\u00f6r\u00fcn\u00fcr")
        ColSafety      = Unesc("G\u00fcvenlik")
        ColSig         = Unesc("\u00dcretici")
        ColDesc        = Unesc("Ne \u0130\u015fe Yarar?")
        ColLayer       = "Katman"
        ColHive        = "Kaynak"
        ColShift       = "Shift"
        ColTarget      = "DLL / Komut Yolu"
        CmDetail       = Unesc("Detay & H\u0131zl\u0131 \u0130\u015flem (\u00c7ift T\u0131k)")
        CmToggle       = Unesc("Kapat / A\u00e7")
        CmShift        = Unesc("Sadece Shift+Sa\u011f T\u0131k ile G\u00f6ster")
        CmDeepSig      = Unesc("Derin Dijital \u0130mza Do\u011frula")
        CmRegedit      = Unesc("Regedit'te A\u00e7")
        CmOpenLoc      = Unesc("Dosya Konumunu A\u00e7")
        CmCopyCls      = Unesc("Teknik Yolu / CLSID Kopyala")
        BtnRegedit     = Unesc("Regedit'te A\u00e7")
        BtnOpenLoc     = Unesc("Konumu A\u00e7")
        BtnDeepSig     = Unesc("Derin \u0130mza")
        InfoDefault    = Unesc("Bir sat\u0131ra t\u0131klay\u0131n (veya \u00e7ift t\u0131klay\u0131n): ne i\u015fe yarad\u0131\u011f\u0131n\u0131 ve kapatman\u0131n g\u00fcvenli olup olmad\u0131\u011f\u0131n\u0131 burada g\u00f6receksiniz.")
        InfoHint       = Unesc("\u0130pucu: Sat\u0131ra sa\u011f t\u0131klayarak Shift ile gizleme, Derin \u0130mza ve Regedit se\u00e7eneklerine ula\u015fabilirsiniz.")
        Win11Title     = Unesc("Windows 11 Sa\u011f T\u0131k Men\u00fc Stili")
        Win11Desc      = Unesc("Windows 11'deki `"Di\u011fer se\u00e7enekleri g\u00f6ster`" ad\u0131m\u0131n\u0131 kald\u0131r\u0131p eski tam sa\u011f t\u0131k men\u00fcs\u00fcne tek t\u0131kla ge\u00e7ebilirsiniz.")
        ChkClassic     = Unesc("Windows 10 Klasik Tam Sa\u011f T\u0131k Men\u00fcs\u00fcn\u00fc Kullan (Alttaki `"Masa\u00fcst\u00fcn\u00fc Yenile`" ile uygulan\u0131r)")
        PresetsTitle   = Unesc("Faydal\u0131 Haz\u0131r K\u0131sayollar (Sisteme Zarar Vermez, Tek T\u0131kla Geri Al\u0131n\u0131r)")
        ChkGroupMenu   = Unesc("Men\u00fcy\u00fc uzatmamak i\u00e7in tek klas\u00f6rde topla: `"ASTR Ara\u00e7lar\u0131 >`"")
        P_TakeOwn      = Unesc("Sahipli\u011fi Al (Take Ownership) - Sadece Shift+Sa\u011f T\u0131k'ta \u00e7\u0131kar, Windows klas\u00f6rlerini korur")
        P_Sha256       = Unesc("SHA256 Do\u011frula - Dosya g\u00fcvenlik kodunu hesaplar ve panoya kopyalar")
        P_Terminal     = Unesc("Klas\u00f6r\u00fc Terminalde A\u00e7 - Sa\u011f t\u0131klanan klas\u00f6rde do\u011frudan Terminal a\u00e7ar")
        P_CopyPath     = Unesc("Yolu Kopyala (T\u0131rnaks\u0131z) - Dosya/klas\u00f6r adresini temiz metin olarak kopyalar")
        SendToTitle    = Unesc("`"G\u00f6nder`" (SendTo) ve `"Yeni`" Dosya Men\u00fcs\u00fc Y\u00f6neticisi")
        LblSendToCol   = Unesc("Sa\u011f T\u0131k > G\u00f6nder (SendTo):")
        LblShellNewCol = Unesc("Sa\u011f T\u0131k > Yeni Dosya (Y\u00f6netici):")
        CustomTitle    = Unesc("Sa\u011f T\u0131k Men\u00fcs\u00fcne Kendi Program\u0131n\u0131 Ekle")
        CustomDesc     = Unesc("Ad\u0131m 1: Men\u00fc ad\u0131n\u0131 yaz\u0131n. Ad\u0131m 2: Nerede g\u00f6r\u00fcnece\u011fini se\u00e7in. Ad\u0131m 3: Program\u0131 se\u00e7ip ekleyin. Parametreler otomatik ayarlan\u0131r.")
        LblCustStep1   = Unesc("1. Men\u00fcde G\u00f6r\u00fcnecek Ad:")
        LblCustStep2   = Unesc("2. Nerede G\u00f6r\u00fcns\u00fcn?")
        LblCustStep3   = Unesc("3. A\u00e7\u0131lacak Program (.exe):")
        ChkCustShift   = Unesc("Sadece Shift bas\u0131l\u0131yken g\u00f6ster (Normal men\u00fcy\u00fc kalabal\u0131kla\u015ft\u0131rmaz)")
        ChkCustAdv     = Unesc("Geli\u015fmi\u015f parametreleri g\u00f6ster (Otomatik doldurulur)")
        LblCustTpl     = Unesc("Tek T\u0131k Haz\u0131r \u015eablonlar")
        TplNotepad     = Unesc("Not Defteri ile A\u00e7 (Dosyalar)")
        TplVsCode      = Unesc("VS Code ile A\u00e7 (Klas\u00f6r \u0130\u00e7i)")
        TplPsAdmin     = Unesc("PowerShell A\u00e7 (Klas\u00f6r \u0130\u00e7i)")
        TplCalc        = Unesc("Hesap Makinesi (Masa\u00fcst\u00fc)")
        LblCustPrev    = Unesc("Canl\u0131 Sa\u011f T\u0131k \u00d6nizlemesi")
        PrevOpen       = Unesc("A\u00e7")
        PrevCopy       = Unesc("Kopyala / \u00d6zellikler")
        PrevDefItem    = Unesc("Yeni K\u0131sayolunuz")
        PrevHintNorm   = Unesc("Normal sa\u011f t\u0131kta g\u00f6r\u00fcn\u00fcr")
        PrevHintShift  = Unesc("Sadece Shift + Sa\u011f T\u0131k ile g\u00f6r\u00fcn\u00fcr")
        BtnAddCustom   = Unesc("Sa\u011f T\u0131k Men\u00fcs\u00fcne Ekle")
        BtnBrowseExe   = Unesc("Program Se\u00e7...")
        UndoTitle      = Unesc("De\u011fi\u015fiklik Ge\u00e7mi\u015fi (Tek T\u0131kla Geri Al) & Profil Yedekleme")
        UndoColDate    = "Tarih"
        UndoColAct     = Unesc("\u0130\u015flem")
        UndoColTarget  = "Hedef"
        UndoColPath    = "Teknik Detay"
        UndoEmptyHdr   = Unesc("Geri Alma G\u00fcvencesi Aktif")
        UndoEmpty      = Unesc("Hen\u00fcz bir de\u011fi\u015fiklik yapmad\u0131n\u0131z. Programda yapt\u0131\u011f\u0131n\u0131z her a\u00e7ma, kapama, SendTo, Yeni Dosya, Klasik Men\u00fc ve \u00f6zel girdi i\u015flemi burada kaydedilir; istedi\u011finiz zaman tek t\u0131kla geri alabilirsiniz.")
        BtnExportProf  = Unesc("Ayarlar\u0131 Yedekle (.json)")
        BtnImportProf  = Unesc("Yedek Y\u00fckle (.json)")
        BtnUndoSel     = Unesc("Se\u00e7iliyi Geri Al")
        BtnUndoAll     = Unesc("Her \u015eeyi \u0130lk Haline D\u00f6nd\u00fcr")
        LogTitle       = Unesc("Canl\u0131 \u0130\u015flem Kayd\u0131")
        BtnUndoLast    = Unesc("\u21a9 Son \u0130\u015flemi Geri Al")
        BtnLogCollapse = Unesc("Daralt \u25bc")
        BtnLogExpand   = Unesc("Geni\u015flet \u25b2")
        BtnClearLog    = "Temizle"
        AccessErr      = Unesc("Bu \u00f6\u011fe Windows taraf\u0131ndan korunuyor (TrustedInstaller / Y\u00f6netici yetkisi gerekli).")
        ScanBusy       = Unesc("Sa\u011f t\u0131k men\u00fcs\u00fc taran\u0131yor...")
        BtnCancel      = Unesc("\u0130ptal Et")
        SafeOk         = Unesc("G\u00fcvenli")
        SafeWarn       = "Dikkat"
        SafeCrit       = Unesc("Sistem Kritik")
        CritConfirm    = Unesc("UYARI: `"{0}`" temel bir Windows sistem \u00f6\u011fesidir.`nKapat\u0131rsan\u0131z baz\u0131 sa\u011f t\u0131k i\u015flevleri \u00e7al\u0131\u015fmayabilir (istedi\u011finiz zaman Geri Al ile a\u00e7abilirsiniz).`n`nYine de kapatmak istiyor musunuz?")
    }
    EN = @{
        WinTitle       = "ASTR ContextLab v3.3 - Right-Click & Shell Manager - Ahmet Seval"
        Subtitle       = "Speed Up, Declutter & Customize Your Right-Click Menu"
        Free           = "100% Free"
        AdminOn        = "Admin: ON"
        AdminOff       = "Standard User"
        ModeSimple     = "Mode: Simple (Recommended)"
        ModeExpert     = "Mode: Expert (Technical)"
        NavScanner     = Unesc("\ud83d\udd0d  Context Menu")
        NavPresets     = Unesc("\u26a1  Quick Tools & Win11")
        NavCustom      = Unesc("\u2795  Add Custom Shortcut")
        NavUndo        = Unesc("\u21a9  Undo & Backup")
        HdrTitle       = "Right-Click Menu Scanner"
        BtnQuickClean  = Unesc("\u2728 Quick Clean")
        BtnIsolate     = "Freeze Test (3rd Party)"
        BtnRescan      = "Refresh (F5)"
        BtnExplorer    = "Refresh Desktop"
        BtnExplorerPnd = Unesc("\u26a0 Apply (Refresh Desktop)")
        KpiTotal       = "TOTAL ITEMS"
        KpiCom         = "EXTENSIONS (DLL/APP)"
        KpiThird       = "3RD PARTY APPS"
        KpiBroken      = "BROKEN (MISSING)"
        KpiDisabled    = "DISABLED"
        SearchPh       = "Search menu or app... (Ctrl+F)"
        ExtPh          = ".zip"
        ShownFmt       = "Showing: {0} / {1}"
        FltAll         = "All"
        Flt3rd         = "3rd Party"
        FltCom         = "Extensions"
        FltBroken      = "Broken"
        FltDis         = "Disabled"
        CtxAll         = "All"
        CtxFile        = "File (*)"
        CtxFolder      = "Folder"
        CtxFolderBg    = "Folder Background"
        CtxDesktop     = "Desktop"
        CtxDrive       = "Drive"
        CtxModern      = "Win11 Modern"
        BtnBatchDis    = "Disable Selected"
        BtnBatchEn     = "Enable Selected"
        ColStatus      = "Active"
        ColName        = "Menu Name"
        ColContext     = "Where Shown"
        ColSafety      = "Safety"
        ColSig         = "Publisher"
        ColDesc        = "What Does It Do?"
        ColLayer       = "Layer"
        ColHive        = "Source"
        ColShift       = "Shift"
        ColTarget      = "DLL / Command Path"
        CmDetail       = "Details & Quick Actions (Double-Click)"
        CmToggle       = "Disable / Enable"
        CmShift        = "Show Only on Shift+Right-Click"
        CmDeepSig      = "Deep Digital Signature Verify"
        CmRegedit      = "Open in Regedit"
        CmOpenLoc      = "Open File Location"
        CmCopyCls      = "Copy Technical Path / CLSID"
        BtnRegedit     = "Open in Regedit"
        BtnOpenLoc     = "Open Location"
        BtnDeepSig     = "Deep Verify"
        InfoDefault    = "Click (or double-click) any row to see what it does and whether it is safe to disable."
        InfoHint       = "Tip: Right-click any row for Shift-Only, Deep Verify, and Regedit options."
        Win11Title     = "Windows 11 Context Menu Style"
        Win11Desc      = "Remove the extra 'Show more options' click and restore the classic full Windows 10 right-click menu."
        ChkClassic     = "Use Classic Full Right-Click Menu (Click 'Refresh Desktop' below to apply)"
        PresetsTitle   = "Useful Built-in Shortcuts (Safe & Fully Reversible)"
        ChkGroupMenu   = "Group into a single submenu: `"ASTR Tools >`""
        P_TakeOwn      = "Take Ownership - Shift+Right-Click only, protects Windows system folders"
        P_Sha256       = "Verify SHA256 - Computes file hash and copies it to clipboard"
        P_Terminal     = "Open in Terminal - Opens Windows Terminal directly in the clicked folder"
        P_CopyPath     = "Copy Path (Unquoted) - Copies clean file/folder path without quotes"
        SendToTitle    = "`"SendTo`" & `"New`" File Menu Manager"
        LblSendToCol   = "Right-Click > SendTo:"
        LblShellNewCol = "Right-Click > New File (Admin):"
        CustomTitle    = "Add Your Own App to Right-Click Menu"
        CustomDesc     = "Step 1: Enter menu name. Step 2: Pick where it appears. Step 3: Pick program. Arguments are set automatically."
        LblCustStep1   = "1. Menu Display Name:"
        LblCustStep2   = "2. Where Should It Appear?"
        LblCustStep3   = "3. Program to Launch (.exe):"
        ChkCustShift   = "Show only while holding Shift (Keeps normal menu clean)"
        ChkCustAdv     = "Show advanced arguments (Auto-filled)"
        LblCustTpl     = "One-Click Templates"
        TplNotepad     = "Open with Notepad (Files)"
        TplVsCode      = "Open with VS Code (Folder Background)"
        TplPsAdmin     = "Open PowerShell Here (Folder Background)"
        TplCalc        = "Calculator (Desktop)"
        LblCustPrev    = "Live Right-Click Preview"
        PrevOpen       = "Open"
        PrevCopy       = "Copy / Properties"
        PrevDefItem    = "Your New Shortcut"
        PrevHintNorm   = "Visible in normal right-click menu"
        PrevHintShift  = "Visible only with Shift + Right-Click"
        BtnAddCustom   = "Add to Right-Click Menu"
        BtnBrowseExe   = "Choose App..."
        UndoTitle      = "Change History (One-Click Undo) & Profile Backup"
        UndoColDate    = "Date"
        UndoColAct     = "Action"
        UndoColTarget  = "Target"
        UndoColPath    = "Technical Detail"
        UndoEmptyHdr   = "One-Click Undo Protection Active"
        UndoEmpty      = "No changes made yet. Every toggle, preset, SendTo, New File, Classic Menu, or custom shortcut is logged here for instant one-click rollback."
        BtnExportProf  = "Backup Settings (.json)"
        BtnImportProf  = "Restore Backup (.json)"
        BtnUndoSel     = "Undo Selected"
        BtnUndoAll     = "Reset Everything to Original"
        LogTitle       = "Live Activity Log"
        BtnUndoLast    = Unesc("\u21a9 Undo Last Action")
        BtnLogCollapse = Unesc("Collapse \u25bc")
        BtnLogExpand   = Unesc("Expand \u25b2")
        BtnClearLog    = "Clear"
        AccessErr      = "Protected by Windows (TrustedInstaller / Administrator required)."
        ScanBusy       = "Scanning right-click menu..."
        BtnCancel      = "Cancel"
        SafeOk         = "Safe"
        SafeWarn       = "Caution"
        SafeCrit       = "System Critical"
        CritConfirm    = "WARNING: `"{0}`" is a core Windows system item.`nDisabling it may affect basic right-click functions (you can undo anytime).`n`nDisable anyway?"
    }
}

# ==============================================================================
# 3. WPF XAML (ASTR WinUtil v21 TASARIM DILI + KOYU SECIM + KALICI YENILE BARI)
# ==============================================================================
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ASTR ContextLab v3.3"
        Height="860" Width="1280" MinHeight="700" MinWidth="1040"
        WindowStartupLocation="CenterScreen"
        Background="#111318" FontFamily="Segoe UI" Foreground="#F8FAFC">
    <Window.Resources>
        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Margin" Value="0,4,0,4"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>
        <Style x:Key="EllipsisCell" TargetType="TextBlock">
            <Setter Property="TextTrimming" Value="CharacterEllipsis"/>
            <Setter Property="VerticalAlignment" Value="Center"/>
            <Setter Property="Padding" Value="4,0,4,0"/>
            <Setter Property="ToolTip" Value="{Binding RelativeSource={RelativeSource Self}, Path=Text}"/>
        </Style>
        <Style TargetType="DataGridCell">
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
            <Style.Triggers>
                <Trigger Property="IsSelected" Value="True">
                    <Setter Property="Background" Value="#1E3A5F"/>
                    <Setter Property="Foreground" Value="#FFFFFF"/>
                </Trigger>
            </Style.Triggers>
        </Style>
        <Style TargetType="Button" x:Key="WinBtn">
            <Setter Property="Background" Value="#1E222B"/>
            <Setter Property="Foreground" Value="#F1F5F9"/>
            <Setter Property="FontSize" Value="11.5"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Padding" Value="10,5"/>
            <Setter Property="BorderBrush" Value="#3F4654"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="HorizontalContentAlignment" Value="Center"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="{TemplateBinding VerticalContentAlignment}"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter Property="Background" Value="#2A2F3A"/>
                                <Setter Property="BorderBrush" Value="#E30A17"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter Property="Background" Value="#181B22"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="Button" x:Key="PrimaryBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#C8102E"/>
            <Setter Property="BorderBrush" Value="#E30A17"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
        </Style>
        <Style TargetType="Button" x:Key="GreenBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#065F46"/>
            <Setter Property="BorderBrush" Value="#22C55E"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
        </Style>
        <Style TargetType="Button" x:Key="BlueBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#0C4A6E"/>
            <Setter Property="BorderBrush" Value="#38BDF8"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
        </Style>
        <Style TargetType="Button" x:Key="WarnBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#451A03"/>
            <Setter Property="BorderBrush" Value="#F59E0B"/>
            <Setter Property="Foreground" Value="#FDE68A"/>
        </Style>
        <Style TargetType="Button" x:Key="DangerBtn" BasedOn="{StaticResource WinBtn}">
            <Setter Property="Background" Value="#3B1219"/>
            <Setter Property="Foreground" Value="#FCA5A5"/>
            <Setter Property="BorderBrush" Value="#B91C1C"/>
        </Style>
        <Style TargetType="ComboBox">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Background" Value="#161B26"/>
            <Setter Property="BorderBrush" Value="#3F4654"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBox">
                        <Grid>
                            <ToggleButton Name="ToggleButton" Focusable="False" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}" ClickMode="Press">
                                <ToggleButton.Template>
                                    <ControlTemplate TargetType="ToggleButton">
                                        <Border Background="#161B26" BorderBrush="#3F4654" BorderThickness="1" CornerRadius="5" Padding="8,4,22,4">
                                            <ContentPresenter VerticalAlignment="Center" HorizontalAlignment="Left"/>
                                        </Border>
                                    </ControlTemplate>
                                </ToggleButton.Template>
                                <ContentPresenter IsHitTestVisible="False" Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" TextBlock.Foreground="#FFFFFF"/>
                            </ToggleButton>
                            <TextBlock Text="v" Foreground="#94A3B8" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,8,0" IsHitTestVisible="False" FontSize="10"/>
                            <Popup Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Slide">
                                <Border Background="#161B26" BorderBrush="#3F4654" BorderThickness="1" CornerRadius="4" MinWidth="{TemplateBinding ActualWidth}">
                                    <ScrollViewer MaxHeight="200"><ItemsPresenter/></ScrollViewer>
                                </Border>
                            </Popup>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="ComboBoxItem">
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="Background" Value="#161B26"/>
            <Setter Property="Padding" Value="8,5"/>
        </Style>
    </Window.Resources>

    <Grid Name="RootGrid">
        <Grid.LayoutTransform>
            <ScaleTransform x:Name="UiScale" ScaleX="1" ScaleY="1"/>
        </Grid.LayoutTransform>
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="240"/>
            <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>

        <!-- SOL DIKEY NAVIGASYON PANELI -->
        <Border Name="HeaderBorder" Grid.Column="0" Background="#0C0F14" BorderBrush="#C8102E" BorderThickness="0,0,2,0" Padding="14,16">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>

                <StackPanel Grid.Row="0" Margin="0,0,0,12">
                    <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="0,0,0,8">
                        <Border Background="#E30A17" Width="46" Height="30" CornerRadius="4" BorderBrush="#FFFFFF" BorderThickness="1" Margin="0,0,10,0">
                            <Canvas Width="46" Height="30">
                                <Ellipse Fill="#FFFFFF" Width="15" Height="15" Canvas.Left="9" Canvas.Top="7.5"/>
                                <Ellipse Fill="#E30A17" Width="12" Height="12" Canvas.Left="12.5" Canvas.Top="9"/>
                                <Polygon Fill="#FFFFFF" Points="28.5,11 29.6,14 32.8,14.1 30.3,15.9 31.1,19 28.5,17.2 25.9,19 26.7,15.9 24.2,14.1 27.4,14"/>
                            </Canvas>
                        </Border>
                        <StackPanel VerticalAlignment="Center">
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="A" FontSize="24" FontWeight="ExtraBold" Foreground="#FFFFFF"/>
                                <TextBlock Text="S" FontSize="24" FontWeight="ExtraBold" Foreground="#FFFFFF"/>
                                <TextBlock Text="TR" FontSize="15" FontWeight="Bold" Foreground="#F1F5F9" VerticalAlignment="Bottom" Margin="2,0,0,3"/>
                            </StackPanel>
                            <TextBlock Text="ContextLab v3.3 | Ahmet Seval" FontSize="9.5" Foreground="#94A3B8" Margin="0,-3,0,0"/>
                        </StackPanel>
                    </StackPanel>
                    <TextBlock Name="TxtAppSubtitle" Text="Sag Tik Yoneticisi" FontSize="10.2" Foreground="#94A3B8" TextWrapping="Wrap"/>
                    <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                        <Border Background="#0C4A6E" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="10" Padding="8,2">
                            <TextBlock Name="FreeBadgeText" Text="100% Ucretsiz" FontSize="10" FontWeight="SemiBold" Foreground="#BAE6FD"/>
                        </Border>
                        <Button Name="BtnVersionNotes" Content="v3.3" Style="{StaticResource WinBtn}" Padding="7,1" FontSize="10" Margin="6,0,0,0"/>
                    </StackPanel>
                </StackPanel>

                <Border Grid.Row="1" Height="1" Background="#1F2430" Margin="0,0,0,10"/>

                <StackPanel Grid.Row="2">
                    <Button Name="NavScanner" Content="Sag Tik Menusu" HorizontalContentAlignment="Left" Background="#C8102E" Foreground="#FFFFFF" BorderBrush="#FFFFFF" BorderThickness="3,0,0,0" Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavPresets" Content="Hizli Araclar" HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1" Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavCustom"  Content="Kendi Kisayolun" HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1" Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,6" Cursor="Hand"/>
                    <Button Name="NavUndo"    Content="Geri Al &amp; Yedek" HorizontalContentAlignment="Left" Background="#141821" Foreground="#CBD5E1" BorderBrush="#242936" BorderThickness="1" Padding="12,10" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,12" Cursor="Hand"/>

                    <Button Name="BtnModeToggle" Content="Mod: Basit" Style="{StaticResource BlueBtn}" Padding="10,7" FontSize="11.5"/>
                </StackPanel>

                <StackPanel Grid.Row="3">
                    <Border Height="1" Background="#1F2430" Margin="0,8,0,10"/>
                    <Border Name="AdminBadge" Background="#334155" CornerRadius="6" Padding="8,5" Margin="0,0,0,8">
                        <TextBlock Name="AdminBadgeText" Text="Yetki..." FontSize="10.8" FontWeight="SemiBold" Foreground="#FFFFFF" HorizontalAlignment="Center"/>
                    </Border>
                    <Grid Margin="0,0,0,6">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="6"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Button Name="BtnLangTR" Grid.Column="0" Content="TR" Style="{StaticResource PrimaryBtn}" Padding="6,5" FontSize="11.5"/>
                        <Button Name="BtnLangEN" Grid.Column="2" Content="EN" Style="{StaticResource WinBtn}" Padding="6,5" FontSize="11.5"/>
                    </Grid>
                    <Button Name="BtnThemeCycle" Content="Tema: Turkiye" Style="{StaticResource WinBtn}" Padding="8,5" FontSize="11" Margin="0,0,0,6"/>
                    <Grid>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="4"/>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="4"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Button Name="BtnZoomOut"   Grid.Column="0" Content="A-"   Style="{StaticResource WinBtn}" Padding="4,4" FontSize="11"/>
                        <Button Name="BtnZoomReset" Grid.Column="2" Content="100%" Style="{StaticResource WinBtn}" Padding="2,4" FontSize="10.5"/>
                        <Button Name="BtnZoomIn"    Grid.Column="4" Content="A+"   Style="{StaticResource WinBtn}" Padding="4,4" FontSize="11"/>
                    </Grid>
                </StackPanel>
            </Grid>
        </Border>

        <!-- SAG ANA CALISMA ALANI -->
        <Grid Grid.Column="1" Margin="12,10,12,10">
            <Grid.RowDefinitions>
                <RowDefinition Height="*"/>
                <RowDefinition Height="110"/>
            </Grid.RowDefinitions>

            <TabControl Name="MainTabControl" Grid.Row="0" Background="Transparent" BorderThickness="0" Margin="0,0,0,8">
                <TabControl.ItemContainerStyle>
                    <Style TargetType="TabItem">
                        <Setter Property="Visibility" Value="Collapsed"/>
                    </Style>
                </TabControl.ItemContainerStyle>

                <!-- SEKME 1: MENU TARAYICI -->
                <TabItem Name="TabScanner" IsSelected="True">
                    <Border Background="#151820" BorderBrush="#262B36" BorderThickness="1" CornerRadius="10" Padding="12">
                        <DockPanel>
                            <StackPanel DockPanel.Dock="Top" Margin="0,0,0,8">
                                <Border Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="8" Padding="12,8" Margin="0,0,0,8">
                                    <DockPanel>
                                        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                            <Button Name="BtnQuickClean" Content="Hizli Temizlik" Style="{StaticResource BlueBtn}" Margin="0,0,6,0"/>
                                            <Button Name="BtnIsolate"    Content="Donma Testi" Style="{StaticResource WarnBtn}" Margin="0,0,6,0"/>
                                            <Button Name="BtnRescan"     Content="Yenile" Style="{StaticResource GreenBtn}"/>
                                        </StackPanel>
                                        <StackPanel VerticalAlignment="Center">
                                            <TextBlock Name="LblHdrTitle" Text="Sag Tik Menu Tarayicisi" FontSize="14.5" FontWeight="Bold" Foreground="#FFFFFF"/>
                                            <TextBlock Name="TxtScanMeta" Text="..." FontSize="11" Foreground="#94A3B8"/>
                                        </StackPanel>
                                    </DockPanel>
                                </Border>

                                <!-- 5 KPI Karti -->
                                <Grid Margin="0,0,0,8">
                                    <Grid.ColumnDefinitions>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                        <ColumnDefinition Width="8"/>
                                        <ColumnDefinition Width="*"/>
                                    </Grid.ColumnDefinitions>
                                    <Border Grid.Column="0" Background="#10131A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="7" Padding="9,6">
                                        <StackPanel>
                                            <TextBlock Name="LblKpiTotal" Text="TOPLAM" FontSize="9" FontWeight="Bold" Foreground="#38BDF8"/>
                                            <TextBlock Name="ValKpiTotal" Text="0" FontSize="17" FontWeight="Bold" Foreground="#FFFFFF"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Grid.Column="2" Background="#10131A" BorderBrush="#A855F7" BorderThickness="1" CornerRadius="7" Padding="9,6">
                                        <StackPanel>
                                            <TextBlock Name="LblKpiCom" Text="EKLENTI" FontSize="9" FontWeight="Bold" Foreground="#C084FC"/>
                                            <TextBlock Name="ValKpiCom" Text="0" FontSize="17" FontWeight="Bold" Foreground="#FFFFFF"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Grid.Column="4" Background="#10131A" BorderBrush="#F59E0B" BorderThickness="1" CornerRadius="7" Padding="9,6">
                                        <StackPanel>
                                            <TextBlock Name="LblKpiThird" Text="3. PARTI" FontSize="9" FontWeight="Bold" Foreground="#FBBF24"/>
                                            <TextBlock Name="ValKpiThird" Text="0" FontSize="17" FontWeight="Bold" Foreground="#FFFFFF"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Grid.Column="6" Background="#10131A" BorderBrush="#FB7185" BorderThickness="1" CornerRadius="7" Padding="9,6">
                                        <StackPanel>
                                            <TextBlock Name="LblKpiBroken" Text="KIRIK" FontSize="9" FontWeight="Bold" Foreground="#FB7185"/>
                                            <TextBlock Name="ValKpiBroken" Text="0" FontSize="17" FontWeight="Bold" Foreground="#FFFFFF"/>
                                        </StackPanel>
                                    </Border>
                                    <Border Grid.Column="8" Background="#10131A" BorderBrush="#EF4444" BorderThickness="1" CornerRadius="7" Padding="9,6">
                                        <StackPanel>
                                            <TextBlock Name="LblKpiDis" Text="KAPALI" FontSize="9" FontWeight="Bold" Foreground="#F87171"/>
                                            <TextBlock Name="ValKpiDis" Text="0" FontSize="17" FontWeight="Bold" Foreground="#FFFFFF"/>
                                        </StackPanel>
                                    </Border>
                                </Grid>

                                <!-- Arama (Temizle X + Sayac), Baglam, Uzanti & Filtre Cubugu -->
                                <DockPanel>
                                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                        <TextBlock Name="TxtFilterCount" Text="" Foreground="#94A3B8" FontSize="11" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                        <Button Name="BtnFltAll"    Content="Tumu" Style="{StaticResource PrimaryBtn}" Padding="9,4" Margin="0,0,4,0"/>
                                        <Button Name="BtnFlt3rd"    Content="3. Parti" Style="{StaticResource WinBtn}" Padding="9,4" Margin="0,0,4,0"/>
                                        <Button Name="BtnFltCom"    Content="Eklentiler" Style="{StaticResource WinBtn}" Padding="9,4" Margin="0,0,4,0"/>
                                        <Button Name="BtnFltBroken" Content="Kirik" Style="{StaticResource WinBtn}" Padding="9,4" Margin="0,0,4,0"/>
                                        <Button Name="BtnFltDis"    Content="Kapalilar" Style="{StaticResource WinBtn}" Padding="9,4"/>
                                    </StackPanel>
                                    <StackPanel Orientation="Horizontal">
                                        <Grid Width="248" Margin="0,0,4,0">
                                            <TextBox Name="TxtSearch" Background="#10131A" Foreground="#FFFFFF" BorderBrush="#3F4654" BorderThickness="1" Padding="7,4,24,4" FontSize="11.5" VerticalContentAlignment="Center"/>
                                            <TextBlock Name="TxtSearchPh" Text="Ara... (Ctrl+F)" Foreground="#64748B" FontSize="11" Margin="9,0,22,0" VerticalAlignment="Center" TextTrimming="CharacterEllipsis" IsHitTestVisible="False"/>
                                            <Button Name="BtnClearSearch" Content="X" Width="20" Height="20" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,3,0" Background="Transparent" Foreground="#94A3B8" BorderThickness="0" FontSize="10.5" Cursor="Hand" Visibility="Collapsed"/>
                                        </Grid>
                                        <ComboBox Name="CmbContext" Width="136" SelectedIndex="0" Margin="2,0,6,0"/>
                                        <StackPanel Name="PanelExtBox" Orientation="Horizontal" Visibility="Collapsed">
                                            <Grid Width="64" Margin="0,0,4,0">
                                                <TextBox Name="TxtExt" Background="#10131A" Foreground="#38BDF8" BorderBrush="#3F4654" BorderThickness="1" Padding="5,4" FontSize="11.5" VerticalContentAlignment="Center"/>
                                                <TextBlock Name="TxtExtPh" Text=".zip" Foreground="#64748B" FontSize="11" Margin="7,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
                                            </Grid>
                                            <Button Name="BtnScanExt" Content=".ext" Style="{StaticResource WinBtn}" Padding="7,4"/>
                                        </StackPanel>
                                    </StackPanel>
                                </DockPanel>
                            </StackPanel>

                            <!-- Alt "Ne Ise Yarar?" Canli Bilgi Karti & Aksiyonlar -->
                            <Border Name="InfoCardBorder" DockPanel.Dock="Bottom" Background="#10131A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="7" Padding="10,7" Margin="0,8,0,0">
                                <DockPanel>
                                    <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" Margin="10,0,0,0">
                                        <Button Name="BtnBatchDis" Content="Secilileri Kapat" Style="{StaticResource WarnBtn}" Padding="8,4" FontSize="11" Margin="0,0,5,0"/>
                                        <Button Name="BtnBatchEn"  Content="Secilileri Ac" Style="{StaticResource GreenBtn}" Padding="8,4" FontSize="11" Margin="0,0,6,0"/>
                                        <StackPanel Name="PanelExpertBtns" Orientation="Horizontal" Visibility="Collapsed">
                                            <Button Name="BtnDeepSig" Content="Derin Imza" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="11" Margin="0,0,5,0"/>
                                            <Button Name="BtnOpenReg" Content="Regedit" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="11" Margin="0,0,5,0"/>
                                            <Button Name="BtnOpenLoc" Content="Konum" Style="{StaticResource WinBtn}" Padding="8,4" FontSize="11"/>
                                        </StackPanel>
                                    </StackPanel>
                                    <StackPanel VerticalAlignment="Center">
                                        <StackPanel Orientation="Horizontal">
                                            <Border Name="BadgeInfoRisk" Background="#1E293B" CornerRadius="4" Padding="6,1" Margin="0,0,8,0" Visibility="Collapsed">
                                                <TextBlock Name="TxtInfoRisk" Text="" FontSize="10.5" FontWeight="Bold" Foreground="#FFFFFF"/>
                                            </Border>
                                            <TextBlock Name="TxtInfoTitle" Text="..." FontSize="12" FontWeight="SemiBold" Foreground="#F8FAFC" TextTrimming="CharacterEllipsis"/>
                                        </StackPanel>
                                        <TextBlock Name="TxtDetail" Text="..." Foreground="#94A3B8" FontSize="11" Margin="0,2,0,0" TextTrimming="CharacterEllipsis"/>
                                    </StackPanel>
                                </DockPanel>
                            </Border>

                            <!-- Ana DataGrid -->
                            <DataGrid Name="GridItems" AutoGenerateColumns="False" CanUserAddRows="False" IsReadOnly="False"
                                      Background="#10131A" RowBackground="#151820" AlternatingRowBackground="#1A1E28"
                                      Foreground="#F1F5F9" BorderBrush="#262B36" GridLinesVisibility="Horizontal" HorizontalGridLinesBrush="#222733"
                                      HeadersVisibility="Column" SelectionMode="Extended" RowHeight="28"
                                      VirtualizingStackPanel.IsVirtualizing="True" VirtualizingStackPanel.VirtualizationMode="Recycling">
                                <DataGrid.RowStyle>
                                    <Style TargetType="DataGridRow">
                                        <Setter Property="Background" Value="#151820"/>
                                        <Setter Property="BorderThickness" Value="0"/>
                                        <Style.Triggers>
                                            <DataTrigger Binding="{Binding RowTone}" Value="Disabled">
                                                <Setter Property="Background" Value="#2A1418"/>
                                                <Setter Property="Foreground" Value="#FCA5A5"/>
                                            </DataTrigger>
                                            <DataTrigger Binding="{Binding RowTone}" Value="Broken">
                                                <Setter Property="Background" Value="#2D1B10"/>
                                                <Setter Property="Foreground" Value="#FDBA74"/>
                                            </DataTrigger>
                                            <DataTrigger Binding="{Binding RowTone}" Value="ThirdCom">
                                                <Setter Property="Background" Value="#252113"/>
                                                <Setter Property="Foreground" Value="#FDE68A"/>
                                            </DataTrigger>
                                            <Trigger Property="IsSelected" Value="True">
                                                <Setter Property="Background" Value="#1E3A5F"/>
                                                <Setter Property="Foreground" Value="#FFFFFF"/>
                                            </Trigger>
                                        </Style.Triggers>
                                    </Style>
                                </DataGrid.RowStyle>
                                <DataGrid.ContextMenu>
                                    <ContextMenu Background="#161B26" Foreground="#FFFFFF" BorderBrush="#3F4654">
                                        <MenuItem Name="CmDetail"  Header="Detay"/>
                                        <MenuItem Name="CmToggle"  Header="Kapat / Ac"/>
                                        <MenuItem Name="CmShift"   Header="Shift"/>
                                        <Separator/>
                                        <MenuItem Name="CmDeepSig" Header="Derin Imza"/>
                                        <MenuItem Name="CmRegedit" Header="Regedit"/>
                                        <MenuItem Name="CmOpenLoc" Header="Konum"/>
                                        <MenuItem Name="CmCopyCls" Header="Kopyala"/>
                                    </ContextMenu>
                                </DataGrid.ContextMenu>
                                <DataGrid.ColumnHeaderStyle>
                                    <Style TargetType="DataGridColumnHeader">
                                        <Setter Property="Background" Value="#1E222B"/>
                                        <Setter Property="Foreground" Value="#F8FAFC"/>
                                        <Setter Property="FontWeight" Value="SemiBold"/>
                                        <Setter Property="Padding" Value="8,5"/>
                                        <Setter Property="BorderBrush" Value="#3F4654"/>
                                        <Setter Property="BorderThickness" Value="0,0,1,1"/>
                                    </Style>
                                </DataGrid.ColumnHeaderStyle>
                                <DataGrid.Columns>
                                    <DataGridTemplateColumn x:Name="ColStatus" Header="Aktif" Width="52">
                                        <DataGridTemplateColumn.CellTemplate>
                                            <DataTemplate>
                                                <CheckBox IsChecked="{Binding IsEnabled, Mode=OneWay}" HorizontalAlignment="Center" VerticalAlignment="Center" Tag="{Binding}"/>
                                            </DataTemplate>
                                        </DataGridTemplateColumn.CellTemplate>
                                    </DataGridTemplateColumn>
                                    <DataGridTextColumn x:Name="ColName"    Header="Menu Adi"       Binding="{Binding DisplayName}"  Width="205" IsReadOnly="True" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColContext" Header="Nerede Gorunur" Binding="{Binding Context}"      Width="112" IsReadOnly="True" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColSafety"  Header="Guvenlik"       Binding="{Binding SafetyText}"   Width="105" IsReadOnly="True" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColSig"     Header="Uretici"        Binding="{Binding Signature}"    Width="135" IsReadOnly="True" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColDesc"    Header="Ne Ise Yarar?"  Binding="{Binding FriendlyDesc}" Width="*"   IsReadOnly="True" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColLayer"   Header="Katman"         Binding="{Binding Layer}"        Width="76"  IsReadOnly="True" Visibility="Collapsed" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColHive"    Header="Kaynak"         Binding="{Binding Hive}"         Width="74"  IsReadOnly="True" Visibility="Collapsed" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColShift"   Header="Shift"          Binding="{Binding ShiftTag}"     Width="56"  IsReadOnly="True" Visibility="Collapsed" ElementStyle="{StaticResource EllipsisCell}"/>
                                    <DataGridTextColumn x:Name="ColTarget"  Header="DLL / Komut"    Binding="{Binding TargetPath}"   Width="240" IsReadOnly="True" Visibility="Collapsed" ElementStyle="{StaticResource EllipsisCell}"/>
                                </DataGrid.Columns>
                            </DataGrid>
                        </DockPanel>
                    </Border>
                </TabItem>

                <!-- SEKME 2: HIZLI ARACLAR, SENDTO, SHELLNEW & WIN11 -->
                <TabItem Name="TabPresets">
                    <Border Background="#151820" BorderBrush="#262B36" BorderThickness="1" CornerRadius="10" Padding="14">
                        <ScrollViewer VerticalScrollBarVisibility="Auto">
                            <StackPanel>
                                <Border Background="#10131A" BorderBrush="#C8102E" BorderThickness="1.5" CornerRadius="9" Padding="14" Margin="0,0,0,12">
                                    <StackPanel>
                                        <TextBlock Name="LblWin11Title" Text="Windows 11 Menu Stili" FontSize="15" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,3"/>
                                        <TextBlock Name="LblWin11Desc" Text="" FontSize="11.5" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,0,0,8"/>
                                        <CheckBox Name="ChkClassic" Content="Klasik Menu" FontSize="12.5" FontWeight="SemiBold"/>
                                    </StackPanel>
                                </Border>

                                <Border Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="9" Padding="14" Margin="0,0,0,12">
                                    <StackPanel>
                                        <TextBlock Name="LblPresetsTitle" Text="Faydali Hazir Kisayollar" FontSize="15" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,8"/>
                                        <CheckBox Name="ChkGroupMenu" Content="ASTR Araclari alt menusu" Foreground="#38BDF8" FontWeight="SemiBold" Margin="0,0,0,8"/>
                                        <CheckBox Name="ChkTakeOwn"  Content="Take Ownership" FontSize="12" Margin="0,0,0,6"/>
                                        <CheckBox Name="ChkSha256"   Content="SHA256" FontSize="12" Margin="0,0,0,6"/>
                                        <CheckBox Name="ChkTerminal" Content="Terminal" FontSize="12" Margin="0,0,0,6"/>
                                        <CheckBox Name="ChkCopyPath" Content="Copy Path" FontSize="12"/>
                                    </StackPanel>
                                </Border>

                                <Border Background="#10131A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="9" Padding="14">
                                    <StackPanel>
                                        <TextBlock Name="LblSendToTitle" Text="Gonder &amp; Yeni Dosya Yoneticisi" FontSize="15" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,10"/>
                                        <Grid>
                                            <Grid.ColumnDefinitions>
                                                <ColumnDefinition Width="*"/>
                                                <ColumnDefinition Width="16"/>
                                                <ColumnDefinition Width="*"/>
                                            </Grid.ColumnDefinitions>
                                            <StackPanel Grid.Column="0">
                                                <TextBlock Name="LblSendToCol" Text="SendTo" FontSize="11.5" FontWeight="SemiBold" Foreground="#38BDF8" Margin="0,0,0,6"/>
                                                <StackPanel Name="PanelSendTo"/>
                                            </StackPanel>
                                            <StackPanel Grid.Column="2">
                                                <TextBlock Name="LblShellNewCol" Text="ShellNew" FontSize="11.5" FontWeight="SemiBold" Foreground="#FBBF24" Margin="0,0,0,6"/>
                                                <StackPanel Name="PanelShellNew"/>
                                            </StackPanel>
                                        </Grid>
                                    </StackPanel>
                                </Border>
                            </StackPanel>
                        </ScrollViewer>
                    </Border>
                </TabItem>

                <!-- SEKME 3: KENDI KISAYOLUNU EKLE -->
                <TabItem Name="TabCustom">
                    <Border Background="#151820" BorderBrush="#262B36" BorderThickness="1" CornerRadius="10" Padding="16">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="1.25*"/>
                                <ColumnDefinition Width="14"/>
                                <ColumnDefinition Width="1*"/>
                            </Grid.ColumnDefinitions>

                            <Border Grid.Column="0" Background="#10131A" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="10" Padding="18" VerticalAlignment="Top">
                                <StackPanel>
                                    <TextBlock Name="LblCustomTitle" Text="Ozel Kisayol Ekle" FontSize="15.5" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,4"/>
                                    <TextBlock Name="LblCustomDesc" Text="" FontSize="11.5" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,0,0,14"/>

                                    <TextBlock Name="LblCustStep1" Text="1." FontSize="11.5" FontWeight="SemiBold" Foreground="#CBD5E1" Margin="0,0,0,4"/>
                                    <TextBox Name="TxtCustName" Background="#161B26" Foreground="#FFFFFF" BorderBrush="#3F4654" Padding="8,5" Margin="0,0,0,10"/>

                                    <TextBlock Name="LblCustStep2" Text="2." FontSize="11.5" FontWeight="SemiBold" Foreground="#CBD5E1" Margin="0,0,0,4"/>
                                    <ComboBox Name="CmbCustCtx" Width="250" HorizontalAlignment="Left" SelectedIndex="0" Margin="0,0,0,10"/>

                                    <TextBlock Name="LblCustStep3" Text="3." FontSize="11.5" FontWeight="SemiBold" Foreground="#CBD5E1" Margin="0,0,0,4"/>
                                    <Grid Margin="0,0,0,10">
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="*"/>
                                            <ColumnDefinition Width="Auto"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBox Name="TxtCustCmd" Grid.Column="0" Background="#161B26" Foreground="#FFFFFF" BorderBrush="#3F4654" Padding="8,5"/>
                                        <Button Name="BtnBrowseExe" Grid.Column="1" Content="Sec..." Style="{StaticResource WinBtn}" Margin="8,0,0,0"/>
                                    </Grid>

                                    <CheckBox Name="ChkCustShift" Content="Shift" Margin="0,2,0,8"/>
                                    <CheckBox Name="ChkCustAdv" Content="Adv" Foreground="#94A3B8" FontSize="11" Margin="0,0,0,6"/>
                                    <TextBox Name="TxtCustArgs" Text="&quot;%1&quot;" Background="#161B26" Foreground="#38BDF8" BorderBrush="#3F4654" Padding="8,5" Margin="0,0,0,12" Visibility="Collapsed"/>

                                    <Button Name="BtnAddCustom" Content="Ekle" Style="{StaticResource PrimaryBtn}" HorizontalAlignment="Left" Padding="18,8" FontSize="12.5"/>
                                </StackPanel>
                            </Border>

                            <StackPanel Grid.Column="2" VerticalAlignment="Top">
                                <Border Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="10" Padding="14" Margin="0,0,0,12">
                                    <StackPanel>
                                        <TextBlock Name="LblCustTpl" Text="Sablonlar" FontSize="13.5" FontWeight="Bold" Foreground="#38BDF8" Margin="0,0,0,8"/>
                                        <Button Name="BtnTplNotepad" Content="Notepad" Style="{StaticResource WinBtn}" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
                                        <Button Name="BtnTplVsCode"  Content="VS Code" Style="{StaticResource WinBtn}" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
                                        <Button Name="BtnTplPsAdmin" Content="PowerShell" Style="{StaticResource WinBtn}" HorizontalContentAlignment="Left" Margin="0,0,0,6"/>
                                        <Button Name="BtnTplCalc"    Content="Calc" Style="{StaticResource WinBtn}" HorizontalContentAlignment="Left"/>
                                    </StackPanel>
                                </Border>

                                <Border Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="10" Padding="14">
                                    <StackPanel>
                                        <TextBlock Name="LblCustPrev" Text="Onizleme" FontSize="13.5" FontWeight="Bold" Foreground="#22C55E" Margin="0,0,0,8"/>
                                        <Border Background="#1F2430" BorderBrush="#475569" BorderThickness="1" CornerRadius="6" Padding="8">
                                            <StackPanel>
                                                <TextBlock Name="TxtPrevOpen" Text="Ac" Foreground="#94A3B8" FontSize="11.5" Margin="4,2"/>
                                                <Border Background="#0C4A6E" BorderBrush="#38BDF8" BorderThickness="1" CornerRadius="4" Padding="6,4" Margin="0,3">
                                                    <TextBlock Name="TxtPreviewItem" Text="..." Foreground="#FFFFFF" FontWeight="Bold" FontSize="12"/>
                                                </Border>
                                                <TextBlock Name="TxtPreviewHint" Text="..." Foreground="#4ADE80" FontSize="10.5" Margin="4,4,0,2"/>
                                                <Border Height="1" Background="#334155" Margin="0,4"/>
                                                <TextBlock Name="TxtPrevCopy" Text="..." Foreground="#64748B" FontSize="11" Margin="4,2"/>
                                            </StackPanel>
                                        </Border>
                                    </StackPanel>
                                </Border>
                            </StackPanel>
                        </Grid>
                    </Border>
                </TabItem>

                <!-- SEKME 4: GERI AL & YEDEKLEME -->
                <TabItem Name="TabUndo">
                    <Border Background="#151820" BorderBrush="#262B36" BorderThickness="1" CornerRadius="10" Padding="12">
                        <DockPanel>
                            <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
                                <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                                    <Button Name="BtnExportProf" Content="Yedekle" Style="{StaticResource WinBtn}" Margin="0,0,6,0"/>
                                    <Button Name="BtnImportProf" Content="Yukle" Style="{StaticResource GreenBtn}" Margin="0,0,10,0"/>
                                    <Button Name="BtnUndoSel"    Content="Seciliyi Geri Al" Style="{StaticResource WarnBtn}" Margin="0,0,6,0"/>
                                    <Button Name="BtnUndoAll"    Content="Sifirla" Style="{StaticResource DangerBtn}"/>
                                </StackPanel>
                                <TextBlock Name="LblUndoTitle" Text="Degisiklik Gecmisi" FontSize="14.5" FontWeight="Bold" Foreground="#FFFFFF" VerticalAlignment="Center"/>
                            </DockPanel>

                            <Grid>
                                <DataGrid Name="GridUndo" AutoGenerateColumns="False" CanUserAddRows="False" IsReadOnly="True"
                                          Background="#10131A" RowBackground="#151820" AlternatingRowBackground="#1A1E28"
                                          Foreground="#F1F5F9" BorderBrush="#262B36" GridLinesVisibility="Horizontal" HorizontalGridLinesBrush="#222733" HeadersVisibility="Column" RowHeight="27">
                                    <DataGrid.ColumnHeaderStyle>
                                        <Style TargetType="DataGridColumnHeader">
                                            <Setter Property="Background" Value="#1E222B"/>
                                            <Setter Property="Foreground" Value="#F8FAFC"/>
                                            <Setter Property="Padding" Value="8,6"/>
                                            <Setter Property="BorderBrush" Value="#3F4654"/>
                                            <Setter Property="BorderThickness" Value="0,0,1,1"/>
                                        </Style>
                                    </DataGrid.ColumnHeaderStyle>
                                    <DataGrid.Columns>
                                        <DataGridTextColumn x:Name="ColUndoDate"   Header="Tarih"  Binding="{Binding Timestamp}"      Width="145" ElementStyle="{StaticResource EllipsisCell}"/>
                                        <DataGridTextColumn x:Name="ColUndoAct"    Header="Islem"  Binding="{Binding FriendlyAction}" Width="165" ElementStyle="{StaticResource EllipsisCell}"/>
                                        <DataGridTextColumn x:Name="ColUndoTarget" Header="Hedef"  Binding="{Binding DisplayName}"    Width="240" ElementStyle="{StaticResource EllipsisCell}"/>
                                        <DataGridTextColumn x:Name="ColUndoPath"   Header="Detay"  Binding="{Binding RegistryPath}"   Width="*"   ElementStyle="{StaticResource EllipsisCell}"/>
                                    </DataGrid.Columns>
                                </DataGrid>

                                <Border Name="UndoEmptyCard" Background="#10131A" BorderBrush="#2E3442" BorderThickness="1" CornerRadius="10" Padding="24" MaxWidth="560" VerticalAlignment="Center" HorizontalAlignment="Center" Visibility="Collapsed">
                                    <StackPanel>
                                        <TextBlock Name="TxtUndoEmptyHdr" Text="..." FontSize="15" FontWeight="Bold" Foreground="#22C55E" HorizontalAlignment="Center" Margin="0,0,0,6"/>
                                        <TextBlock Name="TxtUndoEmpty" Text="" FontSize="12" Foreground="#CBD5E1" TextWrapping="Wrap" TextAlignment="Center"/>
                                    </StackPanel>
                                </Border>
                            </Grid>
                        </DockPanel>
                    </Border>
                </TabItem>
            </TabControl>

            <!-- ALT KALICI UYGULAMA & CANLI ISLEM BARI (TUM SEKMELERDEN ERISILIR) -->
            <Grid Grid.Row="1">
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <Grid Grid.Row="0" Margin="0,0,0,5">
                    <TextBlock Name="LblLogTitle" Text="Canli Islem Kaydi" FontSize="11.5" FontWeight="SemiBold" Foreground="#CBD5E1" VerticalAlignment="Center"/>
                    <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                        <Button Name="BtnExplorer"       Content="Masaustunu Yenile" Style="{StaticResource PrimaryBtn}" Padding="11,3" FontSize="11" Margin="0,0,8,0"/>
                        <Button Name="BtnUndoLastAction" Content="Son Islemi Geri Al" Style="{StaticResource WarnBtn}" Padding="10,3" FontSize="11" Margin="0,0,6,0"/>
                        <Button Name="BtnToggleLog"      Content="Daralt" Style="{StaticResource WinBtn}" Padding="10,3" FontSize="11" Margin="0,0,6,0"/>
                        <Button Name="BtnClearLog"       Content="Temizle" Style="{StaticResource WinBtn}" Padding="10,3" FontSize="11"/>
                    </StackPanel>
                </Grid>
                <TextBox Name="TxtLog" Grid.Row="1" Background="#0A0C10" Foreground="#F1F5F9" FontFamily="Consolas" FontSize="11.5" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" BorderBrush="#262B36" Padding="8"/>
            </Grid>
        </Grid>

        <!-- GLOBAL BUSY OVERLAY -->
        <Grid Name="BusyOverlay" Visibility="Collapsed" Background="#B8080A0F" Panel.ZIndex="999" Grid.ColumnSpan="2">
            <Border Background="#121620" BorderBrush="#C8102E" BorderThickness="1.5" CornerRadius="12" Padding="24,18" Width="450" VerticalAlignment="Center" HorizontalAlignment="Center">
                <StackPanel>
                    <TextBlock Name="TxtBusyTitle" Text="ASTR ContextLab v3.3" FontSize="15" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,4"/>
                    <TextBlock Name="TxtBusyDetail" Text="..." FontSize="11.5" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,0,0,12"/>
                    <ProgressBar Height="10" IsIndeterminate="True" Background="#222733" Foreground="#C8102E" BorderThickness="0"/>
                    <Button Name="BtnBusyCancel" Content="Iptal Et" Style="{StaticResource DangerBtn}" HorizontalAlignment="Right" Margin="0,12,0,0" Padding="12,4"/>
                </StackPanel>
            </Border>
        </Grid>
    </Grid>
</Window>
"@

Set-Trace "[5/9] XAML arayuzu derleniyor (XamlReader::Load)..."
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
Set-Trace "[5/9] XAML basariyla yuklendi."

$names = @(
    "RootGrid","UiScale","HeaderBorder","TxtAppSubtitle","FreeBadgeText","BtnVersionNotes",
    "NavScanner","NavPresets","NavCustom","NavUndo","BtnModeToggle","AdminBadge","AdminBadgeText",
    "BtnLangTR","BtnLangEN","BtnThemeCycle","BtnZoomOut","BtnZoomReset","BtnZoomIn",
    "MainTabControl","TabScanner","TabPresets","TabCustom","TabUndo",
    "LblHdrTitle","TxtScanMeta","BtnQuickClean","BtnIsolate","BtnRescan","BtnExplorer",
    "LblKpiTotal","ValKpiTotal","LblKpiCom","ValKpiCom","LblKpiThird","ValKpiThird","LblKpiBroken","ValKpiBroken","LblKpiDis","ValKpiDis",
    "TxtSearch","TxtSearchPh","BtnClearSearch","CmbContext","PanelExtBox","TxtExt","TxtExtPh","BtnScanExt",
    "TxtFilterCount","BtnFltAll","BtnFlt3rd","BtnFltCom","BtnFltBroken","BtnFltDis",
    "InfoCardBorder","BadgeInfoRisk","TxtInfoRisk","TxtInfoTitle","TxtDetail",
    "BtnBatchDis","BtnBatchEn","PanelExpertBtns","BtnDeepSig","BtnOpenReg","BtnOpenLoc",
    "GridItems","ColStatus","ColName","ColContext","ColSafety","ColSig","ColDesc","ColLayer","ColHive","ColShift","ColTarget",
    "CmDetail","CmToggle","CmShift","CmDeepSig","CmRegedit","CmOpenLoc","CmCopyCls",
    "LblWin11Title","LblWin11Desc","ChkClassic","LblPresetsTitle","ChkGroupMenu","ChkTakeOwn","ChkSha256","ChkTerminal","ChkCopyPath",
    "LblSendToTitle","LblSendToCol","LblShellNewCol","PanelSendTo","PanelShellNew",
    "LblCustomTitle","LblCustomDesc","LblCustStep1","LblCustStep2","LblCustStep3","TxtCustName","CmbCustCtx","TxtCustCmd","BtnBrowseExe","ChkCustShift","ChkCustAdv","TxtCustArgs","BtnAddCustom",
    "LblCustTpl","BtnTplNotepad","BtnTplVsCode","BtnTplPsAdmin","BtnTplCalc","LblCustPrev","TxtPrevOpen","TxtPreviewItem","TxtPreviewHint","TxtPrevCopy",
    "LblUndoTitle","BtnExportProf","BtnImportProf","BtnUndoSel","BtnUndoAll","GridUndo","ColUndoDate","ColUndoAct","ColUndoTarget","ColUndoPath","UndoEmptyCard","TxtUndoEmptyHdr","TxtUndoEmpty",
    "LblLogTitle","BtnUndoLastAction","BtnToggleLog","BtnClearLog","TxtLog",
    "BusyOverlay","TxtBusyTitle","TxtBusyDetail","BtnBusyCancel"
)
Set-Trace "[6/9] 142 WPF kontrolu FindName ile baglaniyor..."
$script:NullControls = @()
foreach ($n in $names) {
    $ctrl = $window.FindName($n)
    if ($null -eq $ctrl) { $script:NullControls += $n }
    Set-Variable -Name $n -Value $ctrl
}
if ($script:NullControls.Count -gt 0) {
    throw ("FindName ile bulunamayan (null) XAML kontrolleri: " + ($script:NullControls -join ", "))
}
Set-Trace "[6/9] Tum kontroller ($($names.Count)) basariyla baglandi."

# DWM Dark Title Bar
$window.Add_SourceInitialized({
    try {
        $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper($window)).Handle
        $val = 1
        [void][AstrCtxNative]::DwmSetWindowAttribute($hwnd, 20, [ref]$val, 4)
    } catch {}
})

# ==============================================================================
# 4. YARDIMCI FONKSIYONLAR (UI, LOG, TAM KAPSAMLI UNDO, EXPLORER RESTART)
# ==============================================================================
function New-Brush([string]$Hex) { (New-Object System.Windows.Media.BrushConverter).ConvertFromString($Hex) }
function Update-UI { $window.Dispatcher.Invoke([Action]{}, [Windows.Threading.DispatcherPriority]::Background) }
function Write-Log {
    param([string]$Msg, [string]$Level = "INFO")
    $TxtLog.AppendText("[$(Get-Date -Format 'HH:mm:ss')] [$Level] $Msg`r`n")
    $TxtLog.ScrollToEnd()
    Update-UI
}

function Show-Busy([string]$Detail) {
    $script:CancelScan = $false
    $TxtBusyDetail.Text = $Detail
    $BusyOverlay.Visibility = "Visible"
    Update-UI
}
function Hide-Busy {
    $BusyOverlay.Visibility = "Collapsed"
    Update-UI
}

function Set-ExplorerPending([bool]$Pending) {
    $script:PendingRestart = $Pending
    $L = $script:Dict[$script:Lang]
    if ($Pending) {
        $BtnExplorer.Content     = $L.BtnExplorerPnd
        $BtnExplorer.Background  = New-Brush "#D97706"
        $BtnExplorer.BorderBrush = New-Brush "#F59E0B"
    } else {
        $BtnExplorer.Content     = $L.BtnExplorer
        $BtnExplorer.Background  = New-Brush "#C8102E"
        $BtnExplorer.BorderBrush = New-Brush "#E30A17"
    }
}

function Get-FriendlyActionName([string]$Act) {
    $isTR = ($script:Lang -eq "TR")
    switch ($Act) {
        "DisableShell"   { if ($isTR) { Unesc("Men\u00fc Kapat\u0131ld\u0131") } else { "Menu Disabled" } }
        "EnableShell"    { if ($isTR) { Unesc("Men\u00fc A\u00e7\u0131ld\u0131") } else { "Menu Enabled" } }
        "DisableShellEx" { if ($isTR) { Unesc("Eklenti Engellendi") } else { "Extension Blocked" } }
        "EnableShellEx"  { if ($isTR) { Unesc("Eklenti A\u00e7\u0131ld\u0131") } else { "Extension Unblocked" } }
        "AddExtended"    { if ($isTR) { Unesc("Shift'e Gizlendi") } else { "Hidden to Shift" } }
        "RemoveExtended" { if ($isTR) { Unesc("Shift Gizleme Kalkt\u0131") } else { "Removed Shift-Only" } }
        "AddCustomKey"   { if ($isTR) { Unesc("\u00d6zel K\u0131sayol Eklendi") } else { "Custom Shortcut Added" } }
        "SetClassicMenu" { if ($isTR) { Unesc("Win11 Men\u00fc Stili") } else { "Win11 Menu Style" } }
        "ToggleSendTo"   { if ($isTR) { Unesc("G\u00f6nder (SendTo)") } else { "SendTo Item" } }
        "ToggleShellNew" { if ($isTR) { Unesc("Yeni Dosya (ShellNew)") } else { "New File (ShellNew)" } }
        "PresetChange"   { if ($isTR) { Unesc("Haz\u0131r K\u0131sayollar") } else { "Built-in Shortcuts" } }
        default          { $Act }
    }
}

function Update-UndoUI {
    $c = $script:UndoItems.Count
    $base = $script:Dict[$script:Lang].BtnUndoLast
    $BtnUndoLastAction.Content = if ($c -gt 0) { "$base ($c)" } else { $base }
    $UndoEmptyCard.Visibility = if ($c -eq 0) { "Visible" } else { "Collapsed" }
}

function Load-UndoLog {
    $script:UndoItems.Clear()
    if (Test-Path $script:UndoFile) {
        try {
            $raw = [System.IO.File]::ReadAllText($script:UndoFile, $script:Utf8NoBom)
            if (-not [string]::IsNullOrWhiteSpace($raw)) {
                $parsed = $raw | ConvertFrom-Json
                $list = if ($parsed -is [System.Array]) { $parsed } elseif ($null -ne $parsed) { @($parsed) } else { @() }
                foreach ($it in $list) {
                    if ($null -eq $it -or -not ($it -is [PSCustomObject]) -or -not $it.PSObject.Properties["Action"]) { continue }
                    Add-Member -InputObject $it -NotePropertyName "FriendlyAction" -NotePropertyValue (Get-FriendlyActionName ([string]$it.Action)) -Force
                    $script:UndoItems.Add($it)
                }
            }
        } catch {}
    }
    Update-UndoUI
}

function Save-UndoLog {
    $arr = @($script:UndoItems)
    $json = if ($arr.Count -eq 0) { "[]" } else { ConvertTo-Json -InputObject $arr -Depth 5 }
    [System.IO.File]::WriteAllText($script:UndoFile, $json, $script:Utf8NoBom)
    Update-UndoUI
}

function Add-UndoEntry([string]$Action, [string]$DisplayName, [string]$RegPath, [string]$ValName, [bool]$PrevExists, $PrevVal) {
    $entry = [PSCustomObject]@{
        Id             = (Get-Date -Format "yyyyMMdd-HHmmss-") + ([guid]::NewGuid().ToString().Substring(0,4))
        Timestamp      = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Action         = $Action
        FriendlyAction = (Get-FriendlyActionName $Action)
        DisplayName    = $DisplayName
        RegistryPath   = $RegPath
        ValueName      = $ValName
        PreviousExists = $PrevExists
        PreviousValue  = $PrevVal
    }
    $script:UndoItems.Insert(0, $entry)
    Save-UndoLog
}

function Invoke-UndoEntry($Entry) {
    try {
        switch ($Entry.Action) {
            "AddCustomKey" {
                if (Test-Path $Entry.RegistryPath) { Remove-Item -Path $Entry.RegistryPath -Recurse -Force -ErrorAction Stop }
            }
            "SetClassicMenu" {
                Set-ClassicMenu ([bool]$Entry.PreviousValue) $false
                $ChkClassic.IsChecked = [bool]$Entry.PreviousValue
            }
            "ToggleSendTo" {
                $fn = $Entry.ValueName
                $restoreActive = [bool]$Entry.PreviousValue
                $src = if ($restoreActive) { Join-Path $script:SendToDisDir $fn } else { Join-Path $script:SendToDir $fn }
                $dst = if ($restoreActive) { Join-Path $script:SendToDir $fn } else { Join-Path $script:SendToDisDir $fn }
                if (Test-Path $src) { Move-Item -Path $src -Destination $dst -Force -ErrorAction Stop }
                Load-SendToAndShellNew
            }
            "ToggleShellNew" {
                $parentReg = $Entry.RegistryPath
                $restoreActive = [bool]$Entry.PreviousValue
                $ap = Join-Path $parentReg "ShellNew"
                $dp = Join-Path $parentReg "ShellNew_ASTR_Disabled"
                if ($restoreActive -and (Test-Path $dp)) { Rename-Item -Path $dp -NewName "ShellNew" -ErrorAction Stop }
                elseif (-not $restoreActive -and (Test-Path $ap)) { Rename-Item -Path $ap -NewName "ShellNew_ASTR_Disabled" -ErrorAction Stop }
                Set-ExplorerPending $true
                Load-SendToAndShellNew
            }
            "PresetChange" {
                $p = $Entry.PreviousValue
                if ($p) {
                    $ChkGroupMenu.IsChecked = [bool]$p.GroupMenu
                    $ChkTakeOwn.IsChecked   = [bool]$p.TakeOwn
                    $ChkSha256.IsChecked    = [bool]$p.Sha256
                    $ChkTerminal.IsChecked  = [bool]$p.Terminal
                    $ChkCopyPath.IsChecked  = [bool]$p.CopyPath
                    Sync-Presets $false
                }
            }
            default {
                if ($Entry.PreviousExists) {
                    if (-not (Test-Path $Entry.RegistryPath)) { New-Item -Path $Entry.RegistryPath -Force | Out-Null }
                    Set-ItemProperty -Path $Entry.RegistryPath -Name $Entry.ValueName -Value $Entry.PreviousValue -Force -ErrorAction Stop
                } else {
                    if (Test-Path $Entry.RegistryPath) {
                        Remove-ItemProperty -Path $Entry.RegistryPath -Name $Entry.ValueName -ErrorAction SilentlyContinue
                    }
                }
                if ($Entry.Action -like "*ShellEx*") { Set-ExplorerPending $true }
            }
        }
        $script:UndoItems.Remove($Entry) | Out-Null
        Save-UndoLog
        Write-Log ((Unesc("Geri al\u0131nd\u0131:")) + " $($Entry.DisplayName) ($($Entry.FriendlyAction))") "OK"
        return $true
    } catch {
        Write-Log "Geri alma hatasi: $($_.Exception.Message)" "ERR"
        return $false
    }
}

function Restart-ExplorerSafe {
    Write-Log (Unesc("Masa\u00fcst\u00fc aray\u00fcz\u00fc yenileniyor (a\u00e7\u0131k klas\u00f6rler korunur)...")) "INFO"
    $openPaths = @()
    try {
        $shell = New-Object -ComObject Shell.Application
        foreach ($win in $shell.Windows()) {
            try {
                if ($win.FullName -like "*explorer.exe" -and $win.LocationURL -like "file:///*") {
                    $openPaths += (New-Object System.Uri($win.LocationURL)).LocalPath
                }
            } catch {}
        }
    } catch {}

    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
    Start-Sleep -Milliseconds 1100
    foreach ($dir in ($openPaths | Select-Object -Unique)) {
        if (Test-Path $dir) { Start-Process explorer.exe -ArgumentList "`"$dir`"" }
    }
    Set-ExplorerPending $false
    Write-Log ((Unesc("Masa\u00fcst\u00fc yenilendi")) + " ($($openPaths.Count) " + (Unesc("a\u00e7\u0131k klas\u00f6r geri y\u00fcklendi)."))) "OK"
}

function Get-RowTone($Item) {
    if (-not $Item.IsEnabled) { return "Disabled" }
    if ($Item.IsBroken)       { return "Broken" }
    if ($Item.Layer -ne "shell" -and (-not $Item.IsMicrosoft)) { return "ThirdCom" }
    return "Normal"
}

# ==============================================================================
# 5. .NET HIZLI TARAMA MOTORU (DELEGATEEXECUTE + PATH + BOS MSIX FILTRESI + TR/EN)
# ==============================================================================
function Invoke-AsyncRegistryScan([string]$ExtraExt = "") {
    Show-Busy $script:Dict[$script:Lang].ScanBusy
    $L = $script:Dict[$script:Lang]
    $isTR = ($script:Lang -eq "TR")
    $ctxLabels = @{
        IsTR     = $isTR
        File     = $L.CtxFile
        Folder   = $L.CtxFolder
        FolderBg = $L.CtxFolderBg
        Desktop  = $L.CtxDesktop
        Drive    = $L.CtxDrive
        Modern   = $L.CtxModern
        SafeOk   = $L.SafeOk
        SafeWarn = $L.SafeWarn
        SafeCrit = $L.SafeCrit
    }

    $ps = [powershell]::Create()
    [void]$ps.AddScript({
        param([string]$ExtParam, [hashtable]$Lbl)
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $isTR = [bool]$Lbl.IsTR
        function U([string]$s) { [System.Text.RegularExpressions.Regex]::Unescape($s) }

        $pubCache = @{}
        $results  = New-Object System.Collections.Generic.List[PSObject]

        $searchDirs = @(
            (Join-Path $env:SystemRoot "System32"),
            (Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0"),
            $env:SystemRoot
        )
        if ($env:PATH) {
            foreach ($pd in ($env:PATH -split ';')) {
                if ($pd -and ($searchDirs -notcontains $pd)) { $searchDirs += $pd }
            }
        }

        function Resolve-ExePath([string]$RawPath) {
            if ([string]::IsNullOrWhiteSpace($RawPath)) { return "" }
            $exp = [Environment]::ExpandEnvironmentVariables($RawPath.Trim())
            if ($exp.StartsWith("\\")) { return "" }
            if ($exp -match '^"([^"]+?\.(dll|exe|bat|cmd|ps1))"') { return $Matches[1] }
            if ($exp -match '^([a-zA-Z]:\\[^,"]+?\.(dll|exe|bat|cmd|ps1))') { return $Matches[1] }
            if ($exp -match '^([a-zA-Z0-9_.-]+\.(dll|exe))') {
                $fn = $Matches[1]
                foreach ($d in $searchDirs) {
                    $cand = Join-Path $d $fn
                    if ([System.IO.File]::Exists($cand)) { return $cand }
                }
            }
            return ""
        }

        function Get-FileMeta([string]$RawPath) {
            $unk = if ($isTR) { "Bilinmiyor" } else { "Unknown" }
            if ([string]::IsNullOrWhiteSpace($RawPath)) {
                return @{ Publisher = $unk; FileDesc = ""; IsBroken = $false; IsMs = $false }
            }
            $clean = Resolve-ExePath $RawPath
            if (-not $clean) {
                return @{ Publisher = $unk; FileDesc = ""; IsBroken = $false; IsMs = $false }
            }
            if ($pubCache.ContainsKey($clean)) { return $pubCache[$clean] }
            if (-not [System.IO.File]::Exists($clean)) {
                $mTxt = if ($isTR) { "Dosya Yok" } else { "Missing File" }
                $dTxt = if ($isTR) { U("Hedef dosya silinmi\u015f") } else { "Target file deleted" }
                $res = @{ Publisher = $mTxt; FileDesc = $dTxt; IsBroken = $true; IsMs = $false }
                $pubCache[$clean] = $res
                return $res
            }
            try {
                $vi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($clean)
                $co = if ($vi.CompanyName) { $vi.CompanyName.Trim() } else { "" }
                $fd = if ($vi.FileDescription) { $vi.FileDescription.Trim() } else { "" }
                $isMs = ($co -match 'Microsoft') -or ($clean -like "$env:SystemRoot\*")
                $p3 = if ($isTR) { "3. Parti" } else { "3rd Party" }
                $pub = if ($isMs) { "Microsoft" } elseif ($co) { $co } else { $p3 }
                $res = @{ Publisher = $pub; FileDesc = $fd; IsBroken = $false; IsMs = $isMs }
            } catch {
                $res = @{ Publisher = $unk; FileDesc = ""; IsBroken = $false; IsMs = $false }
            }
            $pubCache[$clean] = $res
            return $res
        }

        function Resolve-ClsidMeta([string]$Clsid) {
            $hkcr = [Microsoft.Win32.Registry]::ClassesRoot
            $friendly = ""; $dll = ""
            $ck = $null
            try {
                $ck = $hkcr.OpenSubKey("CLSID\$Clsid")
                if ($ck) {
                    $v = [string]$ck.GetValue("")
                    if ($v -and $v -notmatch '^\{') {
                        $friendly = try { [AstrCtxNative]::ResolveIndirectString($v) } catch { $v }
                    }
                }
            } catch {} finally { if ($ck) { $ck.Dispose() } }

            foreach ($sub in @("CLSID\$Clsid\InprocServer32", "WOW6432Node\CLSID\$Clsid\InprocServer32")) {
                $k = $null
                try {
                    $k = $hkcr.OpenSubKey($sub)
                    if ($k) {
                        $v = [string]$k.GetValue("")
                        if ($v) { $dll = $v; break }
                    }
                } catch {} finally { if ($k) { $k.Dispose() } }
            }
            return @{ Name = $friendly; Dll = $dll }
        }

        # Insan dili sozlugu (TR/EN tam Turkce karakterli)
        $knownMap = if ($isTR) {
            @{
                "EPP"                  = @{ Name = "Windows Defender Tarama";                 Desc = U("Dosya veya s\u00fcr\u00fcc\u00fcy\u00fc Microsoft Defender ile vir\u00fcs taramas\u0131ndan ge\u00e7irir."); Crit = $false }
                "Sharing"              = @{ Name = U("A\u011f Payla\u015f\u0131m\u0131 (Sharing)"); Desc = U("Klas\u00f6rleri yerel a\u011fda di\u011fer bilgisayarlarla payla\u015fman\u0131z\u0131 sa\u011flar."); Crit = $false }
                "New"                  = @{ Name = U("Yeni Dosya Men\u00fcs\u00fc (New)");    Desc = U("Sa\u011f t\u0131k > Yeni alt men\u00fcs\u00fcn\u00fc olu\u015fturur. Kapat\u0131rsan\u0131z Yeni men\u00fcs\u00fc gider."); Crit = $true }
                "WorkFolders"          = @{ Name = U("\u0130\u015f Klas\u00f6rleri");         Desc = U("Kurumsal Windows \u0130\u015f Klas\u00f6rleri e\u015fitleme eklentisi."); Crit = $false }
                "EnhancedStorageShell" = @{ Name = U("Geli\u015fmi\u015f Depolama");          Desc = U("\u015eifreli s\u00fcr\u00fcc\u00fcler i\u00e7in Windows depolama eklentisi."); Crit = $false }
                "DesktopSlideshow"     = @{ Name = U("Sonraki Masa\u00fcst\u00fc Resmi");     Desc = U("Slayt g\u00f6sterisi duvar ka\u011f\u0131d\u0131nda sonraki resme ge\u00e7er."); Crit = $false }
                ".SpotlightLearnMore"  = @{ Name = U("Spot I\u015f\u0131\u011f\u0131 Bilgisi"); Desc = U("Masa\u00fcst\u00fc duvar ka\u011f\u0131d\u0131 hakk\u0131nda bilgi a\u00e7ar."); Crit = $false }
                ".SpotlightNextImage"  = @{ Name = U("Sonraki Spot I\u015f\u0131\u011f\u0131 Resmi"); Desc = U("Windows Spot I\u015f\u0131\u011f\u0131 masa\u00fcst\u00fc resmini de\u011fi\u015ftirir."); Crit = $false }
                "EditStickers"         = @{ Name = U("Masa\u00fcst\u00fc \u00c7\u0131kartmalar\u0131"); Desc = U("Windows masa\u00fcst\u00fc \u00e7\u0131kartma d\u00fczenleyicisi."); Crit = $false }
                "Display"              = @{ Name = U("G\u00f6r\u00fcnt\u00fc Ayarlar\u0131"); Desc = U("Ekran \u00e7\u00f6z\u00fcn\u00fcrl\u00fc\u011f\u00fc ve yenileme h\u0131z\u0131 ayarlar\u0131n\u0131 a\u00e7ar."); Crit = $true }
                "Personalize"          = @{ Name = U("Ki\u015fiselle\u015ftir");              Desc = U("Windows tema, renk ve duvar ka\u011f\u0131d\u0131 ayarlar\u0131n\u0131 a\u00e7ar."); Crit = $true }
                "PowerRenameExt"       = @{ Name = "PowerToys PowerRename (Klasik)";          Desc = U("Klasik men\u00fcde toplu dosya yeniden adland\u0131rma. Modern men\u00fc i\u00e7in MSIX s\u00fcr\u00fcm\u00fc ayr\u0131d\u0131r."); Crit = $false }
                "FileLocksmithExt"             = @{ Name = "PowerToys File Locksmith (Klasik)";       Desc = U("Klasik men\u00fcde dosyay\u0131 hangi program\u0131n kilitledi\u011fini g\u00f6sterir."); Crit = $false }
                "removeproperties"             = @{ Name = U("\u00d6zellikleri ve Ki\u015fisel Bilgileri Kald\u0131r"); Desc = U("Dosya meta verilerini (EXIF, yazar, konum vb.) temizleme penceresini a\u00e7ar (Windows yerle\u015fik)."); Crit = $false }
                "UpdateEncryptionSettings"     = @{ Name = U("Dosya Sahipli\u011fi (\u015eifreleme)"); Desc = U("Windows kurumsal dosya \u015fifreleme ve sahiplik (WIP/EFS) alt men\u00fcs\u00fc."); Crit = $false }
                "UpdateEncryptionSettingsWork" = @{ Name = U("Dosya Sahipli\u011fi (\u0130\u015f / WIP)"); Desc = U("Windows kurumsal veri koruma (WIP) dosya sahipli\u011fi alt men\u00fcs\u00fc."); Crit = $false }
            }
        } else {
            @{
                "EPP"                  = @{ Name = "Windows Defender Scan";     Desc = "Scans files or drives with Microsoft Defender."; Crit = $false }
                "Sharing"              = @{ Name = "Network Sharing";           Desc = "Shares folders across your local network."; Crit = $false }
                "New"                  = @{ Name = "New File Submenu";          Desc = "Provides Right-Click > New menu. Disabling removes New menu."; Crit = $true }
                "WorkFolders"          = @{ Name = "Work Folders";              Desc = "Enterprise Windows Work Folders sync extension."; Crit = $false }
                "EnhancedStorageShell" = @{ Name = "Enhanced Storage";          Desc = "Windows shell handler for encrypted drives."; Crit = $false }
                "DesktopSlideshow"     = @{ Name = "Next Desktop Background";   Desc = "Switches to the next slideshow wallpaper."; Crit = $false }
                ".SpotlightLearnMore"  = @{ Name = "Spotlight Wallpaper Info";  Desc = "Shows details about Windows Spotlight background."; Crit = $false }
                ".SpotlightNextImage"  = @{ Name = "Next Spotlight Image";      Desc = "Switches to the next Windows Spotlight wallpaper."; Crit = $false }
                "EditStickers"         = @{ Name = "Desktop Stickers";          Desc = "Windows desktop sticker editor."; Crit = $false }
                "Display"              = @{ Name = "Display Settings";          Desc = "Opens display resolution and refresh rate settings."; Crit = $true }
                "Personalize"          = @{ Name = "Personalize";               Desc = "Opens Windows theme, color and wallpaper settings."; Crit = $true }
                "PowerRenameExt"       = @{ Name = "PowerToys PowerRename (Classic)"; Desc = "Bulk rename for Classic menu (Modern menu uses separate MSIX entry)."; Crit = $false }
                "FileLocksmithExt"             = @{ Name = "PowerToys File Locksmith (Classic)"; Desc = "Shows which process locks a file in Classic menu."; Crit = $false }
                "removeproperties"             = @{ Name = "Remove Properties"; Desc = "Opens dialog to strip file metadata (EXIF, author, location) (Built-in Windows)."; Crit = $false }
                "UpdateEncryptionSettings"     = @{ Name = "File Ownership (Encryption)"; Desc = "Windows enterprise file encryption and ownership (WIP/EFS) submenu."; Crit = $false }
                "UpdateEncryptionSettingsWork" = @{ Name = "File Ownership (Work / WIP)"; Desc = "Windows Information Protection (WIP) file ownership submenu."; Crit = $false }
            }
        }
        $critVerbs = @("open","explore","runas","find","opennewprocess","display","personalize","new")

        function Build-Guidance([string]$RawKey, [string]$DispName, [string]$Layer, [hashtable]$Meta, [bool]$IsSysNative) {
            $isMs = $Meta.IsMs -or $IsSysNative
            if ($Meta.IsBroken) {
                $bd = if ($isTR) { U("Hedef program bilgisayardan silinmi\u015f (hayalet kay\u0131t). G\u00fcvenle kapat\u0131labilir.") } else { "Target app was uninstalled (ghost entry). Safe to disable." }
                return @{ Level = "Safe"; Text = $Lbl.SafeOk; Desc = $bd }
            }
            if ($knownMap.ContainsKey($RawKey)) {
                $km = $knownMap[$RawKey]
                $lv = if ($km.Crit) { "Critical" } else { "Caution" }
                $tx = if ($km.Crit) { $Lbl.SafeCrit } else { $Lbl.SafeWarn }
                return @{ Level = $lv; Text = $tx; Desc = $km.Desc }
            }
            if ($isMs -and ($critVerbs -contains $RawKey.ToLowerInvariant())) {
                $cd = if ($isTR) { U("Temel Windows sistem komutu. Kapat\u0131lmas\u0131 \u00f6nerilmez.") } else { "Core Windows system command. Not recommended to disable." }
                return @{ Level = "Critical"; Text = $Lbl.SafeCrit; Desc = $cd }
            }
            if ($isMs) {
                $d = if ($isTR) {
                    if ($Meta.FileDesc) { "$($Meta.FileDesc) " + (U("(Windows yerle\u015fik \u00f6\u011fesi).")) } else { U("Windows yerle\u015fik sistem \u00f6\u011fesi. \u0130htiyac\u0131n\u0131z yoksa kapatabilirsiniz.") }
                } else {
                    if ($Meta.FileDesc) { "$($Meta.FileDesc) (Built-in Windows item)." } else { "Built-in Windows system item. Disable only if unused." }
                }
                return @{ Level = "Caution"; Text = $Lbl.SafeWarn; Desc = $d }
            }
            $d3 = if ($isTR) {
                if ($Meta.FileDesc) { "$($Meta.FileDesc) - " + (U("3. parti program eklentisi. G\u00fcvenle kapat\u0131labilir.")) }
                elseif ($Layer -ne "shell") { U("3. parti eklenti (DLL/MSIX). Sa\u011f t\u0131k gecikmesi yap\u0131yorsa g\u00fcvenle kapat\u0131labilir.") }
                else { U("3. parti uygulama k\u0131sayolu. G\u00fcvenle kapat\u0131labilir veya Shift'e gizlenebilir.") }
            } else {
                if ($Meta.FileDesc) { "$($Meta.FileDesc) - 3rd party app extension. Safe to disable." }
                elseif ($Layer -ne "shell") { "3rd party extension (DLL/MSIX). Safe to disable if right-click lags." }
                else { "3rd party app shortcut. Safe to disable or hide to Shift." }
            }
            return @{ Level = "Safe"; Text = $Lbl.SafeOk; Desc = $d3 }
        }

        # Blocked CLSID listesi (.NET)
        $blockedSet = @{}
        foreach ($root in @([Microsoft.Win32.Registry]::CurrentUser, [Microsoft.Win32.Registry]::LocalMachine)) {
            $bk = $null
            try {
                $bk = $root.OpenSubKey("Software\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked")
                if ($bk) {
                    foreach ($vn in $bk.GetValueNames()) {
                        if ($vn -match '^\{[0-9A-Fa-f-]+\}$') { $blockedSet[$vn.ToUpperInvariant()] = $true }
                    }
                }
            } catch {} finally { if ($bk) { $bk.Dispose() } }
        }

        $contexts = New-Object System.Collections.Generic.List[hashtable]
        $contexts.Add(@{ Name = $Lbl.File;     Sub = "*" })
        $contexts.Add(@{ Name = $Lbl.Folder;   Sub = "Directory" })
        $contexts.Add(@{ Name = $Lbl.FolderBg; Sub = "Directory\Background" })
        $contexts.Add(@{ Name = $Lbl.Desktop;  Sub = "DesktopBackground" })
        $contexts.Add(@{ Name = $Lbl.Drive;    Sub = "Drive" })

        if (-not [string]::IsNullOrWhiteSpace($ExtParam)) {
            $e = $ExtParam.Trim()
            if (-not $e.StartsWith(".")) { $e = "." + $e }
            $extLbl = if ($isTR) { (U("Uzant\u0131")) + " ($e)" } else { "Ext ($e)" }
            $contexts.Add(@{ Name = $extLbl; Sub = $e })
            try {
                $ek = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey($e)
                if ($ek) {
                    $progId = $ek.GetValue("")
                    $ek.Dispose()
                    if ($progId) { $contexts.Add(@{ Name = $extLbl; Sub = [string]$progId }) }
                }
            } catch {}
        }

        $hives = @(
            @{ Name = "HKLM"; Root = [Microsoft.Win32.Registry]::LocalMachine; Prefix = "HKEY_LOCAL_MACHINE\SOFTWARE\Classes" }
            @{ Name = "HKCU"; Root = [Microsoft.Win32.Registry]::CurrentUser;  Prefix = "HKEY_CURRENT_USER\SOFTWARE\Classes" }
        )

        foreach ($h in $hives) {
            foreach ($ctx in $contexts) {
                # 1. Statik Komutlar (shell)
                $sKey = $null
                try {
                    $sKey = $h.Root.OpenSubKey("SOFTWARE\Classes\$($ctx.Sub)\shell")
                    if ($sKey) {
                        foreach ($sn in $sKey.GetSubKeyNames()) {
                            $sub = $null; $cmdK = $null; $dropK = $null
                            try {
                                $sub = $sKey.OpenSubKey($sn)
                                if (-not $sub) { continue }
                                $rawName = $sub.GetValue("MUIVerb")
                                if (-not $rawName) { $rawName = $sub.GetValue("") }
                                if (-not $rawName) { $rawName = $sn }
                                $disp = try { ([AstrCtxNative]::ResolveIndirectString([string]$rawName)) -replace '&','' } catch { ([string]$rawName) -replace '&','' }
                                if ($knownMap.ContainsKey($sn) -and ($disp -eq $sn -or $disp.StartsWith("."))) { $disp = $knownMap[$sn].Name }

                                $cmdK      = $sub.OpenSubKey("command")
                                $cVal      = if ($cmdK) { [string]$cmdK.GetValue("") } else { "" }
                                $delEx     = if ($cmdK) { [string]$cmdK.GetValue("DelegateExecute") } else { "" }
                                $setUri    = [string]$sub.GetValue("SettingsURI")
                                $expCmd    = [string]$sub.GetValue("ExplorerCommandHandler")
                                $cmdState  = [string]$sub.GetValue("CommandStateHandler")
                                $subCmdRaw = $sub.GetValue("SubCommands")
                                $hasSubCmd = ($null -ne $subCmdRaw)
                                $subCmdVal = if ($hasSubCmd) { [string]$subCmdRaw } else { "" }
                                $dropK     = $sub.OpenSubKey("DropTarget")
                                $dropClsid = if ($dropK) { [string]$dropK.GetValue("CLSID") } else { "" }

                                $isSysNative = $false
                                if (-not $cVal) {
                                    if ($setUri) {
                                        $cVal = $setUri; $isSysNative = $true
                                    } elseif ($delEx -match '^\{') {
                                        $dm = Resolve-ClsidMeta $delEx
                                        $cVal = if ($dm.Dll) { $dm.Dll } else { "DelegateExecute: $delEx" }
                                        if ($cVal -like "*\Windows\*" -or $sn -like "*Spotlight*" -or $sn -eq "EditStickers" -or ((-not $dm.Dll) -and $h.Name -eq "HKLM")) { $isSysNative = $true }
                                    } elseif ($expCmd -match '^\{') {
                                        $em = Resolve-ClsidMeta $expCmd
                                        $cVal = if ($em.Dll) { $em.Dll } else { "Handler: $expCmd" }
                                        if ($cVal -like "*\Windows\*" -or ((-not $em.Dll) -and $h.Name -eq "HKLM")) { $isSysNative = $true }
                                    } elseif ($cmdState -match '^\{') {
                                        $cs = Resolve-ClsidMeta $cmdState
                                        $cVal = if ($cs.Dll) { $cs.Dll } else { "CommandStateHandler: $cmdState" }
                                        if ($cVal -like "*\Windows\*" -or ((-not $cs.Dll) -and $h.Name -eq "HKLM")) { $isSysNative = $true }
                                    } elseif ($dropClsid -match '^\{') {
                                        $dt = Resolve-ClsidMeta $dropClsid
                                        $cVal = if ($dt.Dll) { $dt.Dll } else { "DropTarget: $dropClsid" }
                                        if ($cVal -like "*\Windows\*" -or ((-not $dt.Dll) -and $h.Name -eq "HKLM")) { $isSysNative = $true }
                                    } elseif ([string]$rawName -match '^@([^,]+?\.(dll|exe)),') {
                                        $cVal = $Matches[1]
                                    } elseif ($hasSubCmd) {
                                        $cVal = if ($subCmdVal) { "SubCommands: $subCmdVal" } else { "Windows SubMenu" }
                                        if ($h.Name -eq "HKLM" -and ($subCmdVal -match 'Windows\.' -or [string]$rawName -like '@*' -or $sn -match 'UpdateEncryption|removeproperties|Windows\.')) { $isSysNative = $true }
                                    } elseif ($sn -like ".Spotlight*" -or $sn -eq "EditStickers") {
                                        $cVal = "Windows Shell URI"; $isSysNative = $true
                                    }
                                }

                                $meta = Get-FileMeta $cVal
                                if ($h.Name -eq "HKLM" -and (-not $meta.IsMs) -and ($hasSubCmd -or $cmdState -match '^\{' -or $sn -match '^(removeproperties|UpdateEncryptionSettings)')) {
                                    $isSysNative = $true
                                }
                                if ($isSysNative -and (-not $meta.IsMs)) {
                                    $meta.Publisher = if ($isTR) { "Microsoft (Sistem)" } else { "Microsoft (System)" }
                                    $meta.IsMs = $true
                                }

                                $isEn = ($null -eq $sub.GetValue("LegacyDisable"))
                                $isSh = ($null -ne $sub.GetValue("Extended"))
                                $g    = Build-Guidance $sn $disp "shell" $meta $isSysNative
                                $tone = if (-not $isEn) { "Disabled" } elseif ($meta.IsBroken) { "Broken" } else { "Normal" }

                                $results.Add([PSCustomObject]@{
                                    IsEnabled    = $isEn
                                    DisplayName  = $disp
                                    Context      = $ctx.Name
                                    Layer        = "shell"
                                    Hive         = $h.Name
                                    ShiftTag     = $(if ($isSh) { "Shift" } else { "" })
                                    Signature    = $meta.Publisher
                                    IsMicrosoft  = $meta.IsMs
                                    IsBroken     = $meta.IsBroken
                                    SafetyLevel  = $g.Level
                                    SafetyText   = $g.Text
                                    FriendlyDesc = $g.Desc
                                    TargetPath   = $cVal
                                    RegistryPath = "$($h.Prefix)\$($ctx.Sub)\shell\$sn"
                                    Clsid        = ""
                                    RowTone      = $tone
                                })
                            } catch {} finally {
                                if ($dropK) { $dropK.Dispose() }
                                if ($cmdK)  { $cmdK.Dispose() }
                                if ($sub)   { $sub.Dispose() }
                            }
                        }
                    }
                } catch {} finally { if ($sKey) { $sKey.Dispose() } }

                # 2. COM Eklentileri (shellex)
                $xKey = $null
                try {
                    $xKey = $h.Root.OpenSubKey("SOFTWARE\Classes\$($ctx.Sub)\shellex\ContextMenuHandlers")
                    if ($xKey) {
                        foreach ($xn in $xKey.GetSubKeyNames()) {
                            $sub = $null
                            try {
                                $sub = $xKey.OpenSubKey($xn)
                                if (-not $sub) { continue }
                                $defV = [string]$sub.GetValue("")
                                $clsid = if ($defV -match '^\{[0-9A-Fa-f-]+\}$') { $defV }
                                         elseif ($xn -match '^\{[0-9A-Fa-f-]+\}$') { $xn } else { "" }
                                if (-not $clsid) { continue }

                                $cm   = Resolve-ClsidMeta $clsid
                                $dll  = $cm.Dll
                                $meta = Get-FileMeta $dll
                                $disp = $xn
                                if ($knownMap.ContainsKey($xn)) {
                                    $disp = $knownMap[$xn].Name
                                } elseif ($xn -match '^\{') {
                                    if ($cm.Name) { $disp = $cm.Name }
                                    elseif ($meta.FileDesc) { $disp = $meta.FileDesc }
                                }

                                $isEn = (-not $blockedSet.ContainsKey($clsid.ToUpperInvariant()))
                                $g    = Build-Guidance $xn $disp "shellex" $meta $false
                                $tone = if (-not $isEn) { "Disabled" } elseif ($meta.IsBroken) { "Broken" } elseif (-not $meta.IsMs) { "ThirdCom" } else { "Normal" }

                                $results.Add([PSCustomObject]@{
                                    IsEnabled    = $isEn
                                    DisplayName  = $disp
                                    Context      = $ctx.Name
                                    Layer        = "shellex"
                                    Hive         = $h.Name
                                    ShiftTag     = ""
                                    Signature    = $meta.Publisher
                                    IsMicrosoft  = $meta.IsMs
                                    IsBroken     = $meta.IsBroken
                                    SafetyLevel  = $g.Level
                                    SafetyText   = $g.Text
                                    FriendlyDesc = $g.Desc
                                    TargetPath   = $dll
                                    RegistryPath = "$($h.Prefix)\$($ctx.Sub)\shellex\ContextMenuHandlers\$xn"
                                    Clsid        = $clsid
                                    RowTone      = $tone
                                })
                            } catch {} finally { if ($sub) { $sub.Dispose() } }
                        }
                    }
                } catch {} finally { if ($xKey) { $xKey.Dispose() } }
            }
        }

        # 3. Win11 Modern MSIX (PackagedCom - Bos DLL filtreli)
        $pkgRoot = $null
        try {
            $pkgRoot = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SOFTWARE\Classes\PackagedCom\Package")
            if ($pkgRoot) {
                foreach ($pkgName in $pkgRoot.GetSubKeyNames()) {
                    if ($pkgName -notmatch 'Notepad|Terminal|Paint|Photos|Snipping|Clipchamp|7zip|WinRAR|PowerToys|NanaZip|ShareX|Files|Screen|Explorer|Shell|VLC|Git|Code|Adobe') { continue }
                    $clsKey = $null
                    try {
                        $clsKey = $pkgRoot.OpenSubKey("$pkgName\Class")
                        if (-not $clsKey) { continue }
                        foreach ($clsid in $clsKey.GetSubKeyNames()) {
                            if ($clsid -notmatch '^\{[0-9A-Fa-f-]+\}$') { continue }
                            $ck = $null
                            try {
                                $ck = $clsKey.OpenSubKey($clsid)
                                if (-not $ck) { continue }
                                $dll = [string]$ck.GetValue("DllPath")
                                if ([string]::IsNullOrWhiteSpace($dll)) { continue }
                                $shortPkg = ($pkgName -split '_')[0]
                                $isEn = (-not $blockedSet.ContainsKey($clsid.ToUpperInvariant()))
                                $isMs = ($shortPkg -like "Microsoft.*" -or $shortPkg -like "Windows.*")
                                $pub  = if ($isMs) { "Microsoft" } else { if ($isTR) { "3. Parti (MSIX)" } else { "3rd Party (MSIX)" } }
                                $lv   = if ($isMs) { "Caution" } else { "Safe" }
                                $tx   = if ($isMs) { $Lbl.SafeWarn } else { $Lbl.SafeOk }
                                $desc = if ($isTR) {
                                    if ($isMs) { (U("Windows 11 modern sa\u011f t\u0131k eklentisi")) + " ($shortPkg). " + (U("Klasik men\u00fcde ayr\u0131d\u0131r.")) }
                                    else { U("3. parti Windows 11 modern eklentisi. G\u00fcvenle kapat\u0131labilir.") }
                                } else {
                                    if ($isMs) { "Windows 11 modern context menu extension ($shortPkg)." }
                                    else { "3rd party Windows 11 modern extension. Safe to disable." }
                                }
                                $tone = if (-not $isEn) { "Disabled" } elseif (-not $isMs) { "ThirdCom" } else { "Normal" }

                                $results.Add([PSCustomObject]@{
                                    IsEnabled    = $isEn
                                    DisplayName  = $shortPkg
                                    Context      = $Lbl.Modern
                                    Layer        = "MSIX"
                                    Hive         = "HKLM"
                                    ShiftTag     = ""
                                    Signature    = $pub
                                    IsMicrosoft  = $isMs
                                    IsBroken     = $false
                                    SafetyLevel  = $lv
                                    SafetyText   = $tx
                                    FriendlyDesc = $desc
                                    TargetPath   = $dll
                                    RegistryPath = "HKEY_LOCAL_MACHINE\SOFTWARE\Classes\PackagedCom\Package\$pkgName\Class\$clsid"
                                    Clsid        = $clsid
                                    RowTone      = $tone
                                })
                            } catch {} finally { if ($ck) { $ck.Dispose() } }
                        }
                    } catch {} finally { if ($clsKey) { $clsKey.Dispose() } }
                }
            }
        } catch {} finally { if ($pkgRoot) { $pkgRoot.Dispose() } }

        $sw.Stop()
        return @{ Items = $results; ElapsedMs = $sw.ElapsedMilliseconds }
    }).AddArgument($ExtraExt).AddArgument($ctxLabels)

    $ar = $ps.BeginInvoke()
    while (-not $ar.IsCompleted) {
        if ($script:CancelScan) {
            try { $ps.Stop() } catch {}
            $ps.Dispose()
            Hide-Busy
            Write-Log "Tarama iptal edildi." "WARN"
            return
        }
        Update-UI
        Start-Sleep -Milliseconds 25
    }
    $data = $ps.EndInvoke($ar)[0]
    $ps.Dispose()

    $script:AllItems.Clear()
    foreach ($it in $data.Items) { $script:AllItems.Add($it) }
    $GridItems.ItemsSource = $script:AllItems
    Apply-Filters
    Update-KpiCounts $data.ElapsedMs
    Hide-Busy
    Write-Log ((Unesc("Tarama tamamland\u0131:")) + " $($data.Items.Count) " + (Unesc("\u00f6\u011fe")) + " ($($data.ElapsedMs) ms).") "OK"
}

function Update-KpiCounts([long]$ElapsedMs = -1) {
    $comCnt = ($script:AllItems | Where-Object { $_.Layer -ne "shell" }).Count
    $trdCnt = ($script:AllItems | Where-Object { (-not $_.IsMicrosoft) -and (-not $_.IsBroken) -and ($_.Signature -notin @("Bilinmiyor","Unknown")) }).Count
    $brkCnt = ($script:AllItems | Where-Object { $_.IsBroken }).Count
    $disCnt = ($script:AllItems | Where-Object { -not $_.IsEnabled }).Count
    $ValKpiTotal.Text  = "$($script:AllItems.Count)"
    $ValKpiCom.Text    = "$comCnt"
    $ValKpiThird.Text  = "$trdCnt"
    $ValKpiBroken.Text = "$brkCnt"
    $ValKpiDis.Text    = "$disCnt"
    if ($ElapsedMs -ge 0) {
        $TxtScanMeta.Text = if ($script:Lang -eq "TR") {
            (Unesc(".NET H\u0131zl\u0131 Motor:")) + " $($script:AllItems.Count) " + (Unesc("\u00f6\u011fe")) + " | $ElapsedMs ms"
        } else {
            ".NET Fast Engine: $($script:AllItems.Count) items | $ElapsedMs ms"
        }
    }
}

function Apply-Filters {
    $view = [System.Windows.Data.CollectionViewSource]::GetDefaultView($script:AllItems)
    if (-not $view) { return }
    $q = $TxtSearch.Text.Trim().ToLowerInvariant()
    $ctxSel = if ($CmbContext.SelectedItem) { [string]$CmbContext.SelectedItem } else { $script:Dict[$script:Lang].CtxAll }
    $allLabel = $script:Dict[$script:Lang].CtxAll

    $view.Filter = {
        param($item)
        if ($q -and ($item.DisplayName.ToLowerInvariant() -notlike "*$q*" -and $item.TargetPath.ToLowerInvariant() -notlike "*$q*" -and $item.Signature.ToLowerInvariant() -notlike "*$q*" -and $item.FriendlyDesc.ToLowerInvariant() -notlike "*$q*")) { return $false }
        if ($ctxSel -ne $allLabel -and $item.Context -ne $ctxSel) { return $false }
        switch ($script:QuickFilter) {
            "3rd"    { if ($item.IsMicrosoft -or $item.Signature -in @("Bilinmiyor","Unknown")) { return $false } }
            "COM"    { if ($item.Layer -eq "shell") { return $false } }
            "Broken" { if (-not $item.IsBroken) { return $false } }
            "Dis"    { if ($item.IsEnabled) { return $false } }
        }
        return $true
    }
    $shown = 0
    foreach ($x in $view) { $shown++ }
    $TxtFilterCount.Text = ($script:Dict[$script:Lang].ShownFmt -f $shown, $script:AllItems.Count)
}

function Set-QuickFilter([string]$Mode, $ActiveBtn) {
    $script:QuickFilter = $Mode
    foreach ($b in @($BtnFltAll, $BtnFlt3rd, $BtnFltCom, $BtnFltBroken, $BtnFltDis)) {
        $b.Background  = New-Brush "#1E222B"
        $b.BorderBrush = New-Brush "#3F4654"
    }
    $ActiveBtn.Background  = New-Brush "#C8102E"
    $ActiveBtn.BorderBrush = New-Brush "#FFFFFF"
    Apply-Filters
}

function Set-MenuItemState($Item, [bool]$TargetEnabled, [bool]$Silent = $false) {
    if ($Item.IsEnabled -eq $TargetEnabled) { return $true }

    if ((-not $TargetEnabled) -and ($Item.SafetyLevel -eq "Critical") -and (-not $Silent)) {
        $warnTxt = ($script:Dict[$script:Lang].CritConfirm -f $Item.DisplayName)
        $ans = [System.Windows.MessageBox]::Show($warnTxt, "ASTR ContextLab v3.3", "YesNo", "Warning")
        if ($ans -ne "Yes") { return $false }
    }

    $regPsPath = "Registry::$($Item.RegistryPath)"
    try {
        if ($Item.Layer -eq "shell") {
            if (-not $TargetEnabled) {
                Set-ItemProperty -Path $regPsPath -Name "LegacyDisable" -Value "" -ErrorAction Stop
                Add-UndoEntry "DisableShell" $Item.DisplayName $regPsPath "LegacyDisable" $false $null
                $Item.IsEnabled = $false
                Write-Log ((Unesc("Kapat\u0131ld\u0131:")) + " $($Item.DisplayName)") "OK"
            } else {
                Remove-ItemProperty -Path $regPsPath -Name "LegacyDisable" -ErrorAction Stop
                Add-UndoEntry "EnableShell" $Item.DisplayName $regPsPath "LegacyDisable" $true ""
                $Item.IsEnabled = $true
                Write-Log ((Unesc("A\u00e7\u0131ld\u0131:")) + " $($Item.DisplayName)") "OK"
            }
        } else {
            if (-not (Test-Path $script:BlockedKey)) { New-Item -Path $script:BlockedKey -Force | Out-Null }
            if (-not $TargetEnabled) {
                Set-ItemProperty -Path $script:BlockedKey -Name $Item.Clsid -Value $Item.DisplayName -ErrorAction Stop
                Add-UndoEntry "DisableShellEx" $Item.DisplayName $script:BlockedKey $Item.Clsid $false $null
                $Item.IsEnabled = $false
                Write-Log "Eklenti engellendi: $($Item.DisplayName)" "OK"
            } else {
                Remove-ItemProperty -Path $script:BlockedKey -Name $Item.Clsid -ErrorAction Stop
                Add-UndoEntry "EnableShellEx" $Item.DisplayName $script:BlockedKey $Item.Clsid $true $Item.DisplayName
                $Item.IsEnabled = $true
                Write-Log ((Unesc("Eklenti a\u00e7\u0131ld\u0131:")) + " $($Item.DisplayName)") "OK"
            }
            Set-ExplorerPending $true
        }
        $Item.RowTone = Get-RowTone $Item
        return $true
    } catch {
        Write-Log "$($script:Dict[$script:Lang].AccessErr) [$($Item.DisplayName)]" "WARN"
        if (-not $Silent) {
            [System.Windows.MessageBox]::Show($script:Dict[$script:Lang].AccessErr, "ASTR ContextLab v3.3", "OK", "Warning") | Out-Null
        }
        return $false
    }
}

function Toggle-ShiftExtended($Item) {
    if ($Item.Layer -ne "shell") {
        Write-Log "Shift gizleme yalnizca standart (shell) menulerde calisir." "WARN"
        return
    }
    $regPsPath = "Registry::$($Item.RegistryPath)"
    try {
        if ($Item.ShiftTag -eq "Shift") {
            Remove-ItemProperty -Path $regPsPath -Name "Extended" -ErrorAction Stop
            Add-UndoEntry "RemoveExtended" $Item.DisplayName $regPsPath "Extended" $true ""
            $Item.ShiftTag = ""
            Write-Log "Shift gizleme kaldirildi: $($Item.DisplayName)" "OK"
        } else {
            Set-ItemProperty -Path $regPsPath -Name "Extended" -Value "" -ErrorAction Stop
            Add-UndoEntry "AddExtended" $Item.DisplayName $regPsPath "Extended" $false $null
            $Item.ShiftTag = "Shift"
            Write-Log "Sadece Shift+Sag Tik'a gizlendi: $($Item.DisplayName)" "OK"
        }
        $GridItems.Items.Refresh()
    } catch {
        Write-Log "$($script:Dict[$script:Lang].AccessErr) [$($Item.DisplayName)]" "WARN"
    }
}

function Invoke-DeepVerify($Item) {
    if (-not $Item -or -not $Item.TargetPath) { return }
    $p = [Environment]::ExpandEnvironmentVariables($Item.TargetPath.Trim('"'))
    if ($p -match '^([a-zA-Z]:\\[^,"]+?\.(dll|exe))') { $p = $Matches[1] }
    if (-not (Test-Path $p)) { Write-Log "Dosya bulunamadi: $p" "WARN"; return }
    try {
        $sig = Get-AuthenticodeSignature -FilePath $p -ErrorAction Stop
        $subj = if ($sig.SignerCertificate) { $sig.SignerCertificate.Subject } else { "Yok / Imzasiz" }
        $msg = "Dosya: $p`nDurum: $($sig.Status)`nSertifika: $subj"
        Write-Log "Derin Imza [$($Item.DisplayName)]: $($sig.Status)" "OK"
        [System.Windows.MessageBox]::Show($msg, "ASTR ContextLab - Authenticode", "OK", "Information") | Out-Null
    } catch { Write-Log "Derin Imza hatasi: $($_.Exception.Message)" "ERR" }
}

# Cift Tiklama ile Aninda Detay & Aksiyon Penceresi
function Show-ItemDetailModal($Item) {
    if (-not $Item) { return }
    $isTR = ($script:Lang -eq "TR")
    $dlg = New-Object System.Windows.Window
    $dlg.Title = $Item.DisplayName
    $dlg.Width = 540; $dlg.Height = 360
    $dlg.WindowStartupLocation = "CenterOwner"; $dlg.Owner = $window
    $dlg.Background = New-Brush "#111318"; $dlg.Foreground = New-Brush "#F8FAFC"
    $dlg.ResizeMode = "NoResize"

    $sp = New-Object System.Windows.Controls.StackPanel; $sp.Margin = "16"

    $hdr = New-Object System.Windows.Controls.StackPanel; $hdr.Orientation = "Horizontal"; $hdr.Margin = "0,0,0,10"
    $bdg = New-Object System.Windows.Controls.Border
    $bdg.CornerRadius = "4"; $bdg.Padding = "8,2"; $bdg.Margin = "0,0,10,0"
    $bdg.Background = switch ($Item.SafetyLevel) { "Safe" { New-Brush "#065F46" } "Critical" { New-Brush "#991B1B" } default { New-Brush "#92400E" } }
    $bt = New-Object System.Windows.Controls.TextBlock; $bt.Text = $Item.SafetyText; $bt.Foreground = New-Brush "#FFFFFF"; $bt.FontWeight = "Bold"; $bt.FontSize = 11
    $bdg.Child = $bt; [void]$hdr.Children.Add($bdg)
    $tt = New-Object System.Windows.Controls.TextBlock; $tt.Text = $Item.DisplayName; $tt.FontSize = 15; $tt.FontWeight = "Bold"; $tt.Foreground = New-Brush "#FFFFFF"
    [void]$hdr.Children.Add($tt); [void]$sp.Children.Add($hdr)

    $desc = New-Object System.Windows.Controls.TextBlock
    $desc.Text = $Item.FriendlyDesc; $desc.Foreground = New-Brush "#CBD5E1"; $desc.FontSize = 12; $desc.TextWrapping = "Wrap"; $desc.Margin = "0,0,0,12"
    [void]$sp.Children.Add($desc)

    $box = New-Object System.Windows.Controls.Border
    $box.Background = New-Brush "#151820"; $box.BorderBrush = New-Brush "#2E3442"; $box.BorderThickness = "1"; $box.CornerRadius = "6"; $box.Padding = "10"; $box.Margin = "0,0,0,14"
    $info = New-Object System.Windows.Controls.TextBlock
    $info.FontFamily = "Consolas"; $info.FontSize = 11; $info.Foreground = New-Brush "#94A3B8"; $info.TextWrapping = "Wrap"
    $stTxt = if ($Item.IsEnabled) { if ($isTR) { "AKTIF" } else { "ACTIVE" } } else { if ($isTR) { "KAPALI" } else { "DISABLED" } }
    $info.Text = "Durum  : $stTxt`nKonum  : $($Item.Context) ($($Item.Layer) / $($Item.Hive))`nUretici: $($Item.Signature)`nHedef  : $($Item.TargetPath)`nKayit  : $($Item.RegistryPath)"
    $box.Child = $info; [void]$sp.Children.Add($box)

    $bar = New-Object System.Windows.Controls.WrapPanel; $bar.HorizontalAlignment = "Right"

    $bTog = New-Object System.Windows.Controls.Button
    $bTog.Content = if ($Item.IsEnabled) { if ($isTR) { "Kapat" } else { "Disable" } } else { if ($isTR) { Unesc("A\u00e7") } else { "Enable" } }
    $bTog.Background = if ($Item.IsEnabled) { New-Brush "#C8102E" } else { New-Brush "#065F46" }
    $bTog.Foreground = New-Brush "#FFFFFF"; $bTog.Padding = "12,6"; $bTog.Margin = "0,0,6,0"; $bTog.Cursor = "Hand"
    $bTog.Tag = @{ Item = $Item; Dlg = $dlg }
    $bTog.Add_Click({
        $ctx = $this.Tag
        if (Set-MenuItemState $ctx.Item (-not $ctx.Item.IsEnabled)) { Update-KpiCounts; Apply-Filters; $GridItems.Items.Refresh(); $ctx.Dlg.Close() }
    })
    [void]$bar.Children.Add($bTog)

    if ($Item.Layer -eq "shell") {
        $bSh = New-Object System.Windows.Controls.Button
        $bSh.Content = if ($isTR) { Unesc("Shift'e Gizle / G\u00f6ster") } else { "Toggle Shift-Only" }
        $bSh.Background = New-Brush "#1E222B"; $bSh.Foreground = New-Brush "#FFFFFF"; $bSh.Padding = "10,6"; $bSh.Margin = "0,0,6,0"; $bSh.Cursor = "Hand"
        $bSh.Tag = @{ Item = $Item; Dlg = $dlg }
        $bSh.Add_Click({ $ctx = $this.Tag; Toggle-ShiftExtended $ctx.Item; $ctx.Dlg.Close() })
        [void]$bar.Children.Add($bSh)
    }

    $bSig = New-Object System.Windows.Controls.Button
    $bSig.Content = $script:Dict[$script:Lang].BtnDeepSig
    $bSig.Background = New-Brush "#1E222B"; $bSig.Foreground = New-Brush "#FFFFFF"; $bSig.Padding = "10,6"; $bSig.Margin = "0,0,6,0"; $bSig.Cursor = "Hand"
    $bSig.Tag = $Item
    $bSig.Add_Click({ Invoke-DeepVerify $this.Tag })
    [void]$bar.Children.Add($bSig)

    $bCls = New-Object System.Windows.Controls.Button
    $bCls.Content = if ($isTR) { "Pencereyi Kapat" } else { "Close" }
    $bCls.Background = New-Brush "#334155"; $bCls.Foreground = New-Brush "#FFFFFF"; $bCls.Padding = "10,6"; $bCls.Cursor = "Hand"
    $bCls.Tag = $dlg
    $bCls.Add_Click({ $this.Tag.Close() })
    [void]$bar.Children.Add($bCls)

    [void]$sp.Children.Add($bar)
    $dlg.Content = $sp
    [void]$dlg.ShowDialog()
}

# ==============================================================================
# 6. PRESETS (UNDO), SENDTO (TEMIZ ISIM) & 2 SEVIYELI SHELLNEW (PROGID DAHIL)
# ==============================================================================
function Get-PresetSnapshot {
    return @{
        GroupMenu = [bool]$ChkGroupMenu.IsChecked
        TakeOwn   = [bool]$ChkTakeOwn.IsChecked
        Sha256    = [bool]$ChkSha256.IsChecked
        Terminal  = [bool]$ChkTerminal.IsChecked
        CopyPath  = [bool]$ChkCopyPath.IsChecked
    }
}

function Set-ClassicMenu([bool]$Enable, [bool]$RecordUndo = $true) {
    $prev = Test-Path $script:ClassicKey
    if ($Enable) {
        New-Item -Path $script:ClassicKey -Force | Out-Null
        Set-ItemProperty -Path $script:ClassicKey -Name "(default)" -Value "" -Force
        Write-Log (Unesc("Windows 10 Klasik Men\u00fc a\u00e7\u0131ld\u0131 (Alttaki Masa\u00fcst\u00fcn\u00fc Yenile butonuna bas\u0131n).")) "OK"
    } else {
        $parent = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
        if (Test-Path $parent) { Remove-Item -Path $parent -Recurse -Force -ErrorAction SilentlyContinue }
        Write-Log (Unesc("Windows 11 Modern Men\u00fc a\u00e7\u0131ld\u0131 (Alttaki Masa\u00fcst\u00fcn\u00fc Yenile butonuna bas\u0131n).")) "OK"
    }
    if ($RecordUndo -and ($prev -ne $Enable)) {
        $lbl = if ($Enable) { Unesc("Klasik Men\u00fc A\u00e7\u0131ld\u0131") } else { Unesc("Modern Men\u00fc A\u00e7\u0131ld\u0131") }
        Add-UndoEntry "SetClassicMenu" $lbl $script:ClassicKey "ClassicMenu" $true $prev
    }
    Set-ExplorerPending $true
}

function Sync-Presets([bool]$RecordUndo = $true) {
    if ($RecordUndo -and $script:PresetSnap) {
        Add-UndoEntry "PresetChange" (Unesc("ASTR Haz\u0131r K\u0131sayollar")) "HKCU:\Software\Classes\*\shell\ASTR_*" "Presets" $true $script:PresetSnap
    }
    $cleanPaths = @(
        "HKCU:\Software\Classes\*\shell\ASTR_Menu",
        "HKCU:\Software\Classes\Directory\shell\ASTR_Menu",
        "HKCU:\Software\Classes\Directory\Background\shell\ASTR_Menu",
        "HKCU:\Software\Classes\*\shell\ASTR_TakeOwn",
        "HKCU:\Software\Classes\Directory\shell\ASTR_TakeOwn",
        "HKCU:\Software\Classes\*\shell\ASTR_SHA256",
        "HKCU:\Software\Classes\Directory\shell\ASTR_Terminal",
        "HKCU:\Software\Classes\Directory\Background\shell\ASTR_Terminal",
        "HKCU:\Software\Classes\*\shell\ASTR_CopyPath",
        "HKCU:\Software\Classes\Directory\shell\ASTR_CopyPath"
    )
    foreach ($cp in $cleanPaths) { if (Test-Path $cp) { Remove-Item -Path $cp -Recurse -Force -ErrorAction SilentlyContinue } }

    $grouped = [bool]$ChkGroupMenu.IsChecked
    $wt = Get-Command wt.exe -ErrorAction SilentlyContinue
    $termCmd = if ($wt) { 'wt.exe -d "%V"' } else { 'powershell.exe -NoExit -Command "Set-Location -LiteralPath ''%V''"' }
    $takeCmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Add-Type -AssemblyName System.Windows.Forms; $p=''%1''; if($p -match ''^[A-Za-z]:\\$|^C:\\(Windows|Program Files|ProgramData|Users\\Default)'' ){[System.Windows.Forms.MessageBox]::Show(''Sistem klasoru korumali!'',''ASTR ContextLab''); exit}; $isDir=(Test-Path -LiteralPath $p -PathType Container); $cmd=if($isDir){''takeown /f \"''+$p+''\" /r /d y & icacls \"''+$p+''\" /grant *S-1-5-32-544:F /t''}else{''takeown /f \"''+$p+''\" & icacls \"''+$p+''\" /grant *S-1-5-32-544:F''}; Start-Process cmd.exe -Verb RunAs -ArgumentList (''/c ''+$cmd+'' & pause'')"'
    $shaCmd  = 'powershell.exe -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName System.Windows.Forms; $h=(Get-FileHash -LiteralPath ''%1'' -Algorithm SHA256).Hash; Set-Clipboard $h; [System.Windows.Forms.MessageBox]::Show(\"SHA256 (Panoya Kopyalandi):`n`n$h\",''ASTR ContextLab'')"'
    $cpCmd   = 'powershell.exe -NoProfile -WindowStyle Hidden -Command "Set-Clipboard -Value ''%1''"'

    function Ensure-Group([string]$RootSub) {
        $gp = "HKCU:\Software\Classes\$RootSub\shell\ASTR_Menu"
        if (-not (Test-Path $gp)) {
            New-Item -Path "$gp\shell" -Force | Out-Null
            Set-ItemProperty -Path $gp -Name "MUIVerb" -Value (Unesc("ASTR Ara\u00e7lar\u0131"))
            Set-ItemProperty -Path $gp -Name "SubCommands" -Value ""
            Set-ItemProperty -Path $gp -Name "Icon" -Value "shell32.dll,21"
        }
        return "$gp\shell"
    }

    if ($ChkTakeOwn.IsChecked) {
        $lblTake = Unesc("Sahipli\u011fi Al (Shift)")
        foreach ($sub in @("*","Directory")) {
            $base = if ($grouped) { Ensure-Group $sub } else { "HKCU:\Software\Classes\$sub\shell" }
            $t = "$base\ASTR_TakeOwn"
            New-Item -Path "$t\command" -Force | Out-Null
            Set-ItemProperty -Path $t -Name "(default)" -Value $lblTake
            Set-ItemProperty -Path $t -Name "MUIVerb" -Value $lblTake
            Set-ItemProperty -Path $t -Name "Extended" -Value ""
            Set-ItemProperty -Path $t -Name "HasLUAShield" -Value ""
            Set-ItemProperty -Path "$t\command" -Name "(default)" -Value $takeCmd
        }
    }
    if ($ChkSha256.IsChecked) {
        $lblSha = Unesc("SHA256 Do\u011frula")
        $base = if ($grouped) { Ensure-Group "*" } else { "HKCU:\Software\Classes\*\shell" }
        $t = "$base\ASTR_SHA256"
        New-Item -Path "$t\command" -Force | Out-Null
        Set-ItemProperty -Path $t -Name "(default)" -Value $lblSha
        Set-ItemProperty -Path $t -Name "MUIVerb" -Value $lblSha
        Set-ItemProperty -Path "$t\command" -Name "(default)" -Value $shaCmd
    }
    if ($ChkTerminal.IsChecked) {
        $lblTerm = Unesc("Terminalde A\u00e7")
        foreach ($sub in @("Directory","Directory\Background")) {
            $base = if ($grouped) { Ensure-Group $sub } else { "HKCU:\Software\Classes\$sub\shell" }
            $t = "$base\ASTR_Terminal"
            New-Item -Path "$t\command" -Force | Out-Null
            Set-ItemProperty -Path $t -Name "(default)" -Value $lblTerm
            Set-ItemProperty -Path $t -Name "MUIVerb" -Value $lblTerm
            Set-ItemProperty -Path "$t\command" -Name "(default)" -Value $termCmd
        }
    }
    if ($ChkCopyPath.IsChecked) {
        $lblCp = Unesc("Yolu Kopyala (T\u0131rnaks\u0131z)")
        foreach ($sub in @("*","Directory")) {
            $base = if ($grouped) { Ensure-Group $sub } else { "HKCU:\Software\Classes\$sub\shell" }
            $t = "$base\ASTR_CopyPath"
            New-Item -Path "$t\command" -Force | Out-Null
            Set-ItemProperty -Path $t -Name "(default)" -Value $lblCp
            Set-ItemProperty -Path $t -Name "MUIVerb" -Value $lblCp
            Set-ItemProperty -Path "$t\command" -Name "(default)" -Value $cpCmd
        }
    }
    $script:PresetSnap = Get-PresetSnapshot
    Write-Log ((Unesc("Haz\u0131r k\u0131sayollar g\u00fcncellendi (Alt Men\u00fc:")) + " $grouped).") "OK"
}

function Get-CleanSendToLabel([string]$FileName) {
    $low = $FileName.ToLowerInvariant()
    $isTR = ($script:Lang -eq "TR")
    if ($low -like "*.desklink")       { return $(if ($isTR) { Unesc("Masa\u00fcst\u00fc (K\u0131sayol Olu\u015ftur)") } else { "Desktop (Create Shortcut)" }) }
    if ($low -like "*.mapimail")       { return $(if ($isTR) { Unesc("Posta Al\u0131c\u0131s\u0131 (E-posta)") } else { "Mail Recipient" }) }
    if ($low -like "*.zfsendtotarget") { return $(if ($isTR) { Unesc("S\u0131k\u0131\u015ft\u0131r\u0131lm\u0131\u015f (ZIP) Klas\u00f6r") } else { "Compressed (ZIP) Folder" }) }
    if ($low -like "*.mydocs")         { return $(if ($isTR) { "Belgelerim" } else { "Documents" }) }
    return ($FileName -replace '\.(lnk|LNK|exe|EXE)$','')
}

function Find-ShellNewParent([string]$Ext) {
    $base = "HKLM:\SOFTWARE\Classes\$Ext"
    if (-not (Test-Path $base)) { return $null }
    # Seviye 1: Dogrudan .ext\ShellNew
    if ((Test-Path "$base\ShellNew") -or (Test-Path "$base\ShellNew_ASTR_Disabled")) {
        return @{ Parent = $base; Active = (Test-Path "$base\ShellNew") }
    }
    # Seviye 2: ProgID altinda (ornek: .zip\CompressedFolder\ShellNew, .docx\Word.Document.12\ShellNew)
    foreach ($sub in (Get-ChildItem -Path $base -ErrorAction SilentlyContinue)) {
        $sp = $sub.PSPath
        if ((Test-Path "$sp\ShellNew") -or (Test-Path "$sp\ShellNew_ASTR_Disabled")) {
            $cleanParent = "HKLM:\SOFTWARE\Classes\$Ext\$($sub.PSChildName)"
            return @{ Parent = $cleanParent; Active = (Test-Path "$cleanParent\ShellNew") }
        }
    }
    return $null
}

function Load-SendToAndShellNew {
    $isTR = ($script:Lang -eq "TR")

    # 1. SendTo
    $PanelSendTo.Children.Clear()
    if (-not (Test-Path $script:SendToDisDir)) { New-Item -Path $script:SendToDisDir -ItemType Directory -Force | Out-Null }
    $items = @()
    if (Test-Path $script:SendToDir) {
        Get-ChildItem $script:SendToDir -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne "desktop.ini" } | ForEach-Object {
            $items += @{ Name = $_.Name; Label = (Get-CleanSendToLabel $_.Name); Active = $true }
        }
    }
    Get-ChildItem $script:SendToDisDir -File -ErrorAction SilentlyContinue | ForEach-Object {
        $items += @{ Name = $_.Name; Label = (Get-CleanSendToLabel $_.Name); Active = $false }
    }
    foreach ($it in ($items | Sort-Object Label)) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Content = $it.Label
        $cb.ToolTip = "Dosya: $($it.Name)"
        $cb.IsChecked = $it.Active
        $cb.Tag = @{ FileName = $it.Name; Label = $it.Label }
        $cb.Add_Click({
            $info = $this.Tag
            $newAct = [bool]$this.IsChecked
            $src = if ($newAct) { Join-Path $script:SendToDisDir $info.FileName } else { Join-Path $script:SendToDir $info.FileName }
            $dst = if ($newAct) { Join-Path $script:SendToDir $info.FileName } else { Join-Path $script:SendToDisDir $info.FileName }
            try {
                if (Test-Path $src) { Move-Item -Path $src -Destination $dst -Force -ErrorAction Stop }
                Add-UndoEntry "ToggleSendTo" $info.Label $script:SendToDir $info.FileName $true (-not $newAct)
                Write-Log "Gonder (SendTo): $($info.Label) -> Aktif=$newAct" "OK"
            } catch {
                Write-Log "SendTo hatasi: $($_.Exception.Message)" "WARN"
                $this.IsChecked = (-not $newAct)
            }
        })
        [void]$PanelSendTo.Children.Add($cb)
    }

    # 2. ShellNew (2 Seviyeli: Dogrudan + ProgID Alt Anahtari)
    $PanelShellNew.Children.Clear()
    $exts = @(
        @{ Ext = ".txt";  TR = Unesc("Yeni Metin Belgesi (.txt)");                  EN = "New Text Document (.txt)" }
        @{ Ext = ".bmp";  TR = Unesc("Yeni Bitmap Resmi (.bmp)");                   EN = "New Bitmap Image (.bmp)" }
        @{ Ext = ".zip";  TR = Unesc("Yeni S\u0131k\u0131\u015ft\u0131r\u0131lm\u0131\u015f Klas\u00f6r (.zip)"); EN = "New Compressed Folder (.zip)" }
        @{ Ext = ".rtf";  TR = Unesc("Yeni Zengin Metin (.rtf)");                   EN = "New Rich Text Document (.rtf)" }
        @{ Ext = ".lnk";  TR = Unesc("Yeni K\u0131sayol (.lnk)");                   EN = "New Shortcut (.lnk)" }
        @{ Ext = ".docx"; TR = Unesc("Yeni Word Belgesi (.docx)");                  EN = "New Word Document (.docx)" }
        @{ Ext = ".xlsx"; TR = Unesc("Yeni Excel Tablosu (.xlsx)");                 EN = "New Excel Worksheet (.xlsx)" }
        @{ Ext = ".pptx"; TR = Unesc("Yeni PowerPoint Sunusu (.pptx)");             EN = "New PowerPoint Presentation (.pptx)" }
        @{ Ext = ".ps1";  TR = Unesc("Yeni PowerShell Beti\u011fi (.ps1)");         EN = "New PowerShell Script (.ps1)" }
    )
    foreach ($ex in $exts) {
        $found = Find-ShellNewParent $ex.Ext
        if (-not $found) { continue }
        $lbl = if ($isTR) { $ex.TR } else { $ex.EN }
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Content = $lbl
        $cb.ToolTip = $found.Parent
        $cb.IsChecked = $found.Active
        $cb.Tag = @{ Ext = $ex.Ext; Label = $lbl; Parent = $found.Parent }
        $cb.Add_Click({
            $info = $this.Tag
            $newAct = [bool]$this.IsChecked
            $ap = Join-Path $info.Parent "ShellNew"
            $dp = Join-Path $info.Parent "ShellNew_ASTR_Disabled"
            try {
                if ($newAct -and (Test-Path $dp)) {
                    Rename-Item -Path $dp -NewName "ShellNew" -ErrorAction Stop
                    Add-UndoEntry "ToggleShellNew" $info.Label $info.Parent $info.Ext $true $false
                    Set-ExplorerPending $true
                    Write-Log "Yeni Dosya acildi: $($info.Label)" "OK"
                } elseif (-not $newAct -and (Test-Path $ap)) {
                    Rename-Item -Path $ap -NewName "ShellNew_ASTR_Disabled" -ErrorAction Stop
                    Add-UndoEntry "ToggleShellNew" $info.Label $info.Parent $info.Ext $true $true
                    Set-ExplorerPending $true
                    Write-Log "Yeni Dosya kapatildi: $($info.Label)" "OK"
                }
            } catch {
                Write-Log "ShellNew ($($info.Ext)): Yonetici yetkisi gerekli." "WARN"
                $this.IsChecked = (-not $newAct)
            }
        })
        [void]$PanelShellNew.Children.Add($cb)
    }
}

# ==============================================================================
# 7. BASIT / UZMAN MOD, TEMA, DIL, NAVIGASYON & OLAYLAR
# ==============================================================================
function Apply-ViewMode {
    $L = $script:Dict[$script:Lang]
    if ($script:ExpertMode) {
        $BtnModeToggle.Content      = $L.ModeExpert
        $BtnModeToggle.Background   = New-Brush "#451A03"
        $BtnModeToggle.BorderBrush  = New-Brush "#F59E0B"
        $ColLayer.Visibility        = "Visible"
        $ColHive.Visibility         = "Visible"
        $ColShift.Visibility        = "Visible"
        $ColTarget.Visibility       = "Visible"
        $PanelExtBox.Visibility     = "Visible"
        $PanelExpertBtns.Visibility = "Visible"
    } else {
        $BtnModeToggle.Content      = $L.ModeSimple
        $BtnModeToggle.Background   = New-Brush "#0C4A6E"
        $BtnModeToggle.BorderBrush  = New-Brush "#38BDF8"
        $ColLayer.Visibility        = "Collapsed"
        $ColHive.Visibility         = "Collapsed"
        $ColShift.Visibility        = "Collapsed"
        $ColTarget.Visibility       = "Collapsed"
        $PanelExtBox.Visibility     = "Collapsed"
        $PanelExpertBtns.Visibility = "Collapsed"
    }
}

function Get-ThemeLabel {
    $isTR = ($script:Lang -eq "TR")
    switch ($script:ThemeMode) {
        "Turkey" { if ($isTR) { Unesc("Tema: T\u00fcrkiye \u263e\u2605") } else { Unesc("Theme: Turkey \u263e\u2605") } }
        "Dark"   { if ($isTR) { "Tema: Koyu" } else { "Theme: Dark" } }
        "Light"  { if ($isTR) { Unesc("Tema: A\u00e7\u0131k") } else { "Theme: Light" } }
        default  { if ($isTR) { "Tema: Oto" } else { "Theme: Auto" } }
    }
}

function Apply-AppTheme([string]$Mode) {
    $script:ThemeMode = $Mode
    $res = $Mode
    if ($Mode -eq "Auto") {
        try {
            $v = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -ErrorAction Stop).AppsUseLightTheme
            $res = if ($v -eq 0) { "Dark" } else { "Light" }
        } catch { $res = "Dark" }
    }
    switch ($res) {
        "Turkey" {
            $window.Background         = New-Brush "#180A0D"
            $HeaderBorder.Background   = New-Brush "#8C0A1B"
            $HeaderBorder.BorderBrush  = New-Brush "#FFFFFF"
            $TxtLog.Background         = New-Brush "#100608"
            $TxtLog.Foreground         = New-Brush "#F8FAFC"
            $LblLogTitle.Foreground    = New-Brush "#FECACA"
        }
        "Light" {
            $window.Background         = New-Brush "#E2E8F0"
            $HeaderBorder.Background   = New-Brush "#1E293B"
            $HeaderBorder.BorderBrush  = New-Brush "#C8102E"
            $TxtLog.Background         = New-Brush "#FFFFFF"
            $TxtLog.Foreground         = New-Brush "#0F172A"
            $LblLogTitle.Foreground    = New-Brush "#1E293B"
        }
        default {
            $window.Background         = New-Brush "#111318"
            $HeaderBorder.Background   = New-Brush "#0C0F14"
            $HeaderBorder.BorderBrush  = New-Brush "#C8102E"
            $TxtLog.Background         = New-Brush "#0A0C10"
            $TxtLog.Foreground         = New-Brush "#F1F5F9"
            $LblLogTitle.Foreground    = New-Brush "#CBD5E1"
        }
    }
    $BtnThemeCycle.Content = Get-ThemeLabel
}

function Populate-ContextCombos {
    $script:SuppressCombo = $true
    $L = $script:Dict[$script:Lang]
    $CmbContext.Items.Clear()
    foreach ($x in @($L.CtxAll, $L.CtxFile, $L.CtxFolder, $L.CtxFolderBg, $L.CtxDesktop, $L.CtxDrive, $L.CtxModern)) {
        [void]$CmbContext.Items.Add($x)
    }
    $CmbContext.SelectedIndex = 0

    $CmbCustCtx.Items.Clear()
    foreach ($x in @($L.CtxFile, $L.CtxFolder, $L.CtxFolderBg, $L.CtxDesktop)) {
        [void]$CmbCustCtx.Items.Add($x)
    }
    $CmbCustCtx.SelectedIndex = 0
    $script:SuppressCombo = $false
}

function Update-CustomPreview {
    $L = $script:Dict[$script:Lang]
    $nm = $TxtCustName.Text.Trim()
    $TxtPreviewItem.Text = if ($nm) { $nm } else { $L.PrevDefItem }
    $ctxTxt = if ($CmbCustCtx.SelectedItem) { [string]$CmbCustCtx.SelectedItem } else { "" }
    $baseHint = if ($ChkCustShift.IsChecked) { $L.PrevHintShift } else { $L.PrevHintNorm }
    $TxtPreviewHint.Text = "$baseHint ($ctxTxt)"
}

function Set-Language([string]$Lang) {
    $script:Lang = $Lang
    $L = $script:Dict[$Lang]
    $window.Title = $L.WinTitle
    if ($Lang -eq "TR") {
        $BtnLangTR.Background = New-Brush "#C8102E"; $BtnLangTR.BorderBrush = New-Brush "#FFFFFF"
        $BtnLangEN.Background = New-Brush "#1E222B"; $BtnLangEN.BorderBrush = New-Brush "#3F4654"
    } else {
        $BtnLangEN.Background = New-Brush "#C8102E"; $BtnLangEN.BorderBrush = New-Brush "#FFFFFF"
        $BtnLangTR.Background = New-Brush "#1E222B"; $BtnLangTR.BorderBrush = New-Brush "#3F4654"
    }
    $AdminBadge.Background     = New-Brush ($(if ($script:IsAdmin) { "#065F46" } else { "#92400E" }))
    $AdminBadgeText.Text       = if ($script:IsAdmin) { $L.AdminOn } else { $L.AdminOff }
    $TxtAppSubtitle.Text       = $L.Subtitle
    $FreeBadgeText.Text        = $L.Free
    $NavScanner.Content        = $L.NavScanner
    $NavPresets.Content        = $L.NavPresets
    $NavCustom.Content         = $L.NavCustom
    $NavUndo.Content           = $L.NavUndo
    $LblHdrTitle.Text          = $L.HdrTitle
    $BtnQuickClean.Content     = $L.BtnQuickClean
    $BtnIsolate.Content        = $L.BtnIsolate
    $BtnRescan.Content         = $L.BtnRescan
    Set-ExplorerPending $script:PendingRestart
    $LblKpiTotal.Text          = $L.KpiTotal
    $LblKpiCom.Text            = $L.KpiCom
    $LblKpiThird.Text          = $L.KpiThird
    $LblKpiBroken.Text         = $L.KpiBroken
    $LblKpiDis.Text            = $L.KpiDisabled
    $TxtSearchPh.Text          = $L.SearchPh
    $TxtExtPh.Text             = $L.ExtPh
    $BtnFltAll.Content         = $L.FltAll
    $BtnFlt3rd.Content         = $L.Flt3rd
    $BtnFltCom.Content         = $L.FltCom
    $BtnFltBroken.Content      = $L.FltBroken
    $BtnFltDis.Content         = $L.FltDis
    $BtnBatchDis.Content       = $L.BtnBatchDis
    $BtnBatchEn.Content        = $L.BtnBatchEn
    $ColStatus.Header          = $L.ColStatus
    $ColName.Header            = $L.ColName
    $ColContext.Header         = $L.ColContext
    $ColSafety.Header          = $L.ColSafety
    $ColSig.Header             = $L.ColSig
    $ColDesc.Header            = $L.ColDesc
    $ColLayer.Header           = $L.ColLayer
    $ColHive.Header            = $L.ColHive
    $ColShift.Header           = $L.ColShift
    $ColTarget.Header          = $L.ColTarget
    $CmDetail.Header           = $L.CmDetail
    $CmToggle.Header           = $L.CmToggle
    $CmShift.Header            = $L.CmShift
    $CmDeepSig.Header          = $L.CmDeepSig
    $CmRegedit.Header          = $L.CmRegedit
    $CmOpenLoc.Header          = $L.CmOpenLoc
    $CmCopyCls.Header          = $L.CmCopyCls
    $BtnOpenReg.Content        = $L.BtnRegedit
    $BtnOpenLoc.Content        = $L.BtnOpenLoc
    $BtnDeepSig.Content        = $L.BtnDeepSig
    $TxtInfoTitle.Text         = $L.InfoDefault
    $TxtDetail.Text            = $L.InfoHint
    $LblWin11Title.Text        = $L.Win11Title
    $LblWin11Desc.Text         = $L.Win11Desc
    $ChkClassic.Content        = $L.ChkClassic
    $LblPresetsTitle.Text      = $L.PresetsTitle
    $ChkGroupMenu.Content      = $L.ChkGroupMenu
    $ChkTakeOwn.Content        = $L.P_TakeOwn
    $ChkSha256.Content         = $L.P_Sha256
    $ChkTerminal.Content       = $L.P_Terminal
    $ChkCopyPath.Content       = $L.P_CopyPath
    $LblSendToTitle.Text       = $L.SendToTitle
    $LblSendToCol.Text         = $L.LblSendToCol
    $LblShellNewCol.Text       = $L.LblShellNewCol
    $LblCustomTitle.Text       = $L.CustomTitle
    $LblCustomDesc.Text        = $L.CustomDesc
    $LblCustStep1.Text         = $L.LblCustStep1
    $LblCustStep2.Text         = $L.LblCustStep2
    $LblCustStep3.Text         = $L.LblCustStep3
    $ChkCustShift.Content      = $L.ChkCustShift
    $ChkCustAdv.Content        = $L.ChkCustAdv
    $LblCustTpl.Text           = $L.LblCustTpl
    $BtnTplNotepad.Content     = $L.TplNotepad
    $BtnTplVsCode.Content      = $L.TplVsCode
    $BtnTplPsAdmin.Content     = $L.TplPsAdmin
    $BtnTplCalc.Content        = $L.TplCalc
    $LblCustPrev.Text          = $L.LblCustPrev
    $TxtPrevOpen.Text          = $L.PrevOpen
    $TxtPrevCopy.Text          = $L.PrevCopy
    $BtnAddCustom.Content      = $L.BtnAddCustom
    $BtnBrowseExe.Content      = $L.BtnBrowseExe
    $LblUndoTitle.Text         = $L.UndoTitle
    $ColUndoDate.Header        = $L.UndoColDate
    $ColUndoAct.Header         = $L.UndoColAct
    $ColUndoTarget.Header      = $L.UndoColTarget
    $ColUndoPath.Header        = $L.UndoColPath
    $TxtUndoEmptyHdr.Text      = $L.UndoEmptyHdr
    $TxtUndoEmpty.Text         = $L.UndoEmpty
    $BtnExportProf.Content     = $L.BtnExportProf
    $BtnImportProf.Content     = $L.BtnImportProf
    $BtnUndoSel.Content        = $L.BtnUndoSel
    $BtnUndoAll.Content        = $L.BtnUndoAll
    $LblLogTitle.Text          = $L.LogTitle
    $BtnToggleLog.Content      = if ($script:LogCollapsed) { $L.BtnLogExpand } else { $L.BtnLogCollapse }
    $BtnClearLog.Content       = $L.BtnClearLog
    $BtnBusyCancel.Content     = $L.BtnCancel
    $BtnThemeCycle.Content     = Get-ThemeLabel
    foreach ($u in $script:UndoItems) { if ($u -and $u.PSObject.Properties["Action"]) { Add-Member -InputObject $u -NotePropertyName "FriendlyAction" -NotePropertyValue (Get-FriendlyActionName ([string]$u.Action)) -Force } }
    $GridUndo.Items.Refresh()
    Populate-ContextCombos
    Update-CustomPreview
    Apply-ViewMode
    Update-UndoUI
}

function Select-NavPage([int]$Index) {
    $MainTabControl.SelectedIndex = $Index
    $btns = @($NavScanner, $NavPresets, $NavCustom, $NavUndo)
    for ($i = 0; $i -lt $btns.Count; $i++) {
        if ($i -eq $Index) {
            $btns[$i].Background = New-Brush "#C8102E"; $btns[$i].Foreground = New-Brush "#FFFFFF"
            $btns[$i].BorderBrush = New-Brush "#FFFFFF"; $btns[$i].BorderThickness = New-Object System.Windows.Thickness(3,0,0,0)
        } else {
            $btns[$i].Background = New-Brush "#141821"; $btns[$i].Foreground = New-Brush "#CBD5E1"
            $btns[$i].BorderBrush = New-Brush "#242936"; $btns[$i].BorderThickness = New-Object System.Windows.Thickness(1)
        }
    }
    if ($Index -eq 1) { Load-SendToAndShellNew }
}

$NavScanner.Add_Click({ Select-NavPage 0 })
$NavPresets.Add_Click({ Select-NavPage 1 })
$NavCustom.Add_Click({  Select-NavPage 2 })
$NavUndo.Add_Click({    Select-NavPage 3 })

$BtnModeToggle.Add_Click({
    $script:ExpertMode = -not $script:ExpertMode
    Apply-ViewMode
})

$BtnLangTR.Add_Click({ Set-Language "TR"; Load-SendToAndShellNew; Invoke-AsyncRegistryScan $TxtExt.Text })
$BtnLangEN.Add_Click({ Set-Language "EN"; Load-SendToAndShellNew; Invoke-AsyncRegistryScan $TxtExt.Text })
$BtnThemeCycle.Add_Click({
    $next = switch ($script:ThemeMode) { "Turkey" { "Dark" } "Dark" { "Light" } "Light" { "Auto" } default { "Turkey" } }
    Apply-AppTheme $next
})

function Set-UiZoom([double]$Scale) {
    if ($Scale -lt 0.75) { $Scale = 0.75 }; if ($Scale -gt 1.45) { $Scale = 1.45 }
    $script:ZoomLevel = [math]::Round($Scale, 2)
    $UiScale.ScaleX = $script:ZoomLevel; $UiScale.ScaleY = $script:ZoomLevel
    $BtnZoomReset.Content = "$([int]([math]::Round($script:ZoomLevel * 100)))%"
}
$BtnZoomOut.Add_Click({ Set-UiZoom ($script:ZoomLevel - 0.10) })
$BtnZoomIn.Add_Click({  Set-UiZoom ($script:ZoomLevel + 0.10) })
$BtnZoomReset.Add_Click({ Set-UiZoom 1.0 })
$window.Add_PreviewMouseWheel({
    param($s, $e)
    if ([System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control) {
        if ($e.Delta -gt 0) { Set-UiZoom ($script:ZoomLevel + 0.05) } else { Set-UiZoom ($script:ZoomLevel - 0.05) }
        $e.Handled = $true
    }
})

$BtnVersionNotes.Add_Click({
    [System.Windows.MessageBox]::Show("ASTR ContextLab v3.3 (Ahmet Seval)`n`n- Basit Mod / Uzman Modu gecisi`n- .NET Hizli Motor + DelegateExecute/PATH/GUID + bos MSIX DLL filtresi`n- 2 Seviyeli ShellNew (ProgID dahil) & Temiz SendTo Yoneticisi`n- Her sekmeden erisilen kalici Masaustunu Yenile butonu`n- Satira cift tiklayinca Aninda Detay & Aksiyon penceresi`n- Tek Tik Hizli Temizlik & Tam Kapsamli Atomik Geri Alma (Undo)`n- Kisayollar: Ctrl+F (Ara), F5 (Yenile), Esc (Temizle)", "ASTR ContextLab v3.3", "OK", "Information") | Out-Null
})

$BtnBusyCancel.Add_Click({ $script:CancelScan = $true })
$BtnRescan.Add_Click({ Invoke-AsyncRegistryScan $TxtExt.Text })
$BtnScanExt.Add_Click({ Invoke-AsyncRegistryScan $TxtExt.Text })
$BtnExplorer.Add_Click({ Restart-ExplorerSafe })

# Tek Tik Hizli Temizlik Sihirbazi (Kirik yoksa 3. Parti filtresine dogrudan gecis)
$BtnQuickClean.Add_Click({
    $broken = @($script:AllItems | Where-Object { $_.IsBroken -and $_.IsEnabled })
    if ($broken.Count -gt 0) {
        $listTxt = ($broken | Select-Object -First 10 | ForEach-Object { "- $($_.DisplayName) ($($_.Context))" }) -join "`n"
        $ans = [System.Windows.MessageBox]::Show("Hedef dosyasi silinmis $($broken.Count) adet kirik/hayalet sag tik ogesi bulundu:`n`n$listTxt`n`nTumu guvenle kapatilsin mi? (Istediginiz zaman Geri Al ile acabilirsiniz.)", "ASTR Hizli Temizlik", "YesNo", "Question")
        if ($ans -eq "Yes") {
            $cnt = 0
            foreach ($b in $broken) { if (Set-MenuItemState $b $false $true) { $cnt++ } }
            Update-KpiCounts; Apply-Filters; $GridItems.Items.Refresh()
            Write-Log "Hizli Temizlik: $cnt adet kirik kayit kapatildi." "OK"
        }
    } else {
        $trd = @($script:AllItems | Where-Object { (-not $_.IsMicrosoft) -and (-not $_.IsBroken) -and ($_.Signature -notin @("Bilinmiyor","Unknown")) -and $_.IsEnabled })
        if ($trd.Count -gt 0) {
            $msg = "Sisteminizde kirik/hayalet sag tik kaydi yok.`n`nKapatilabilir $($trd.Count) adet 3. parti program ogesi bulundu. Bunlari simdi listede filtreleyip gormek ister misiniz?"
            if ([System.Windows.MessageBox]::Show($msg, "ASTR Hizli Temizlik", "YesNo", "Information") -eq "Yes") {
                Set-QuickFilter "3rd" $BtnFlt3rd
            }
        } else {
            [System.Windows.MessageBox]::Show("Harika! Sisteminizde ne kirik kayit ne de aktif 3. parti sag tik kalabaligi var.", "ASTR Hizli Temizlik", "OK", "Information") | Out-Null
        }
    }
})

# Donma Testi (3. Parti COM Izolasyonu)
$BtnIsolate.Add_Click({
    $targets = @($script:AllItems | Where-Object { $_.Layer -ne "shell" -and (-not $_.IsMicrosoft) -and $_.IsEnabled })
    if ($targets.Count -eq 0) {
        [System.Windows.MessageBox]::Show("Aktif 3. parti eklenti (COM/MSIX) bulunamadi. Sag tik menunuz temiz gorunuyor.", "Donma Testi", "OK", "Information") | Out-Null
        return
    }
    $ans = [System.Windows.MessageBox]::Show("Sag tik donmalarini test etmek icin $($targets.Count) adet 3. parti eklenti gecici olarak kapatilsin mi?`n`n(Geri Al sekmesinden tek tikla hepsini geri acabilirsiniz.)", "Donma Testi (3. Parti)", "YesNo", "Question")
    if ($ans -ne "Yes") { return }
    $cnt = 0
    foreach ($t in $targets) { if (Set-MenuItemState $t $false $true) { $cnt++ } }
    Update-KpiCounts; Apply-Filters; $GridItems.Items.Refresh()
    Write-Log "Donma Testi: $cnt adet 3. parti eklenti kapatildi. Masaustunu Yenile'ye basin." "OK"
})

$TxtSearch.Add_TextChanged({
    $empty = [string]::IsNullOrEmpty($TxtSearch.Text)
    $TxtSearchPh.Visibility    = if ($empty) { "Visible" } else { "Collapsed" }
    $BtnClearSearch.Visibility = if ($empty) { "Collapsed" } else { "Visible" }
    Apply-Filters
})
$BtnClearSearch.Add_Click({ $TxtSearch.Text = ""; $TxtSearch.Focus() })
$TxtExt.Add_TextChanged({
    $TxtExtPh.Visibility = if ([string]::IsNullOrEmpty($TxtExt.Text)) { "Visible" } else { "Collapsed" }
})
$CmbContext.Add_SelectionChanged({ if (-not $script:SuppressCombo -and $script:AllItems.Count -gt 0) { Apply-Filters } })
$BtnFltAll.Add_Click({    Set-QuickFilter "All"    $BtnFltAll })
$BtnFlt3rd.Add_Click({    Set-QuickFilter "3rd"    $BtnFlt3rd })
$BtnFltCom.Add_Click({    Set-QuickFilter "COM"    $BtnFltCom })
$BtnFltBroken.Add_Click({ Set-QuickFilter "Broken" $BtnFltBroken })
$BtnFltDis.Add_Click({    Set-QuickFilter "Dis"    $BtnFltDis })

$GridItems.AddHandler([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent, [System.Windows.RoutedEventHandler]{
    param($s, $e)
    if ($e.OriginalSource -is [System.Windows.Controls.CheckBox]) {
        $item = $e.OriginalSource.Tag
        if ($item) {
            Set-MenuItemState $item (-not $item.IsEnabled) | Out-Null
            Update-KpiCounts
            Apply-Filters
            $GridItems.Items.Refresh()
        }
    }
})

# Satira cift tiklayinca Aninda Detay Penceresi (CheckBox ve baslik haric)
$GridItems.Add_MouseDoubleClick({
    param($s, $e)
    $orig = $e.OriginalSource
    if ($orig -is [System.Windows.Controls.CheckBox]) { return }
    $cur = $orig
    while ($cur -ne $null) {
        if ($cur -is [System.Windows.Controls.Primitives.DataGridColumnHeader]) { return }
        if ($cur -is [System.Windows.Controls.CheckBox]) { return }
        if ($cur -is [System.Windows.Controls.DataGridRow]) {
            if ($GridItems.SelectedItem) { Show-ItemDetailModal $GridItems.SelectedItem }
            return
        }
        $cur = [System.Windows.Media.VisualTreeHelper]::GetParent($cur)
    }
})

# Canli "Ne Ise Yarar?" Bilgi Karti
$GridItems.Add_SelectionChanged({
    $sel = $GridItems.SelectedItem
    if ($sel) {
        $BadgeInfoRisk.Visibility = "Visible"
        $TxtInfoRisk.Text = $sel.SafetyText
        $BadgeInfoRisk.Background = switch ($sel.SafetyLevel) {
            "Safe"     { New-Brush "#065F46" }
            "Critical" { New-Brush "#991B1B" }
            default    { New-Brush "#92400E" }
        }
        $TxtInfoTitle.Text = "$($sel.DisplayName)  -  $($sel.FriendlyDesc)"
        $cl = if ($sel.Clsid) { " | CLSID: $($sel.Clsid)" } else { "" }
        $TxtDetail.Text = if ($script:ExpertMode) { "$($sel.RegistryPath)$cl" } else { "$($script:Dict[$script:Lang].ColSig): $($sel.Signature) | $($script:Dict[$script:Lang].ColContext): $($sel.Context)" }
    }
})

$BtnBatchDis.Add_Click({
    $sels = @($GridItems.SelectedItems)
    if ($sels.Count -eq 0) { return }
    foreach ($it in $sels) { Set-MenuItemState $it $false $true | Out-Null }
    Update-KpiCounts; Apply-Filters; $GridItems.Items.Refresh()
})
$BtnBatchEn.Add_Click({
    $sels = @($GridItems.SelectedItems)
    if ($sels.Count -eq 0) { return }
    foreach ($it in $sels) { Set-MenuItemState $it $true $true | Out-Null }
    Update-KpiCounts; Apply-Filters; $GridItems.Items.Refresh()
})

$CmDetail.Add_Click({ if ($GridItems.SelectedItem) { Show-ItemDetailModal $GridItems.SelectedItem } })
$CmToggle.Add_Click({
    $sel = $GridItems.SelectedItem
    if ($sel) { Set-MenuItemState $sel (-not $sel.IsEnabled) | Out-Null; Update-KpiCounts; Apply-Filters; $GridItems.Items.Refresh() }
})
$CmShift.Add_Click({ if ($GridItems.SelectedItem) { Toggle-ShiftExtended $GridItems.SelectedItem } })
$CmDeepSig.Add_Click({ Invoke-DeepVerify $GridItems.SelectedItem })
$BtnDeepSig.Add_Click({ Invoke-DeepVerify $GridItems.SelectedItem })

$openRegAction = {
    $sel = $GridItems.SelectedItem
    if ($sel) {
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Regedit" -Name "LastKey" -Value "Computer\$($sel.RegistryPath)" -Force
        Start-Process regedit.exe
    }
}
$openLocAction = {
    $sel = $GridItems.SelectedItem
    if ($sel -and $sel.TargetPath) {
        $p = [Environment]::ExpandEnvironmentVariables($sel.TargetPath.Trim('"'))
        if ($p -match '^([a-zA-Z]:\\[^,"]+?\.(dll|exe))') { $p = $Matches[1] }
        if (Test-Path $p) { Start-Process explorer.exe -ArgumentList "/select,`"$p`"" }
    }
}
$BtnOpenReg.Add_Click($openRegAction); $CmRegedit.Add_Click($openRegAction)
$BtnOpenLoc.Add_Click($openLocAction); $CmOpenLoc.Add_Click($openLocAction)
$CmCopyCls.Add_Click({
    $sel = $GridItems.SelectedItem
    if ($sel) {
        $val = if ($sel.Clsid) { $sel.Clsid } else { $sel.RegistryPath }
        Set-Clipboard -Value $val
        Write-Log "Panoya kopyalandi: $val" "INFO"
    }
})

Set-Trace "[7/9] Olaylar (Events) ve Preset durumlari yukleniyor..."
# Presets Baslangic Durumu
$ChkClassic.IsChecked   = Test-Path $script:ClassicKey
$ChkGroupMenu.IsChecked = (Test-Path "HKCU:\Software\Classes\*\shell\ASTR_Menu") -or (Test-Path "HKCU:\Software\Classes\Directory\shell\ASTR_Menu")
$ChkTakeOwn.IsChecked   = (Test-Path "HKCU:\Software\Classes\*\shell\ASTR_TakeOwn") -or (Test-Path "HKCU:\Software\Classes\*\shell\ASTR_Menu\shell\ASTR_TakeOwn")
$ChkSha256.IsChecked    = (Test-Path "HKCU:\Software\Classes\*\shell\ASTR_SHA256")  -or (Test-Path "HKCU:\Software\Classes\*\shell\ASTR_Menu\shell\ASTR_SHA256")
$ChkTerminal.IsChecked  = (Test-Path "HKCU:\Software\Classes\Directory\shell\ASTR_Terminal") -or (Test-Path "HKCU:\Software\Classes\Directory\shell\ASTR_Menu\shell\ASTR_Terminal")
$ChkCopyPath.IsChecked  = (Test-Path "HKCU:\Software\Classes\*\shell\ASTR_CopyPath") -or (Test-Path "HKCU:\Software\Classes\*\shell\ASTR_Menu\shell\ASTR_CopyPath")
$script:PresetSnap      = Get-PresetSnapshot

$ChkClassic.Add_Click({   Set-ClassicMenu ([bool]$ChkClassic.IsChecked) $true })
$ChkGroupMenu.Add_Click({ Sync-Presets $true })
$ChkTakeOwn.Add_Click({   Sync-Presets $true })
$ChkSha256.Add_Click({    Sync-Presets $true })
$ChkTerminal.Add_Click({  Sync-Presets $true })
$ChkCopyPath.Add_Click({  Sync-Presets $true })

# Ozel Girdi: Otomatik Parametre + Canli Onizleme + Sablonlar
$TxtCustName.Add_TextChanged({ Update-CustomPreview })
$ChkCustShift.Add_Click({ Update-CustomPreview })
$ChkCustAdv.Add_Click({
    $TxtCustArgs.Visibility = if ($ChkCustAdv.IsChecked) { "Visible" } else { "Collapsed" }
})
$CmbCustCtx.Add_SelectionChanged({
    if ($script:SuppressCombo) { return }
    $idx = $CmbCustCtx.SelectedIndex
    if ($idx -in @(0,1)) { $TxtCustArgs.Text = '"%1"' }
    elseif ($idx -eq 2)  { $TxtCustArgs.Text = '"%V"' }
    else                 { $TxtCustArgs.Text = "" }
    Update-CustomPreview
})

$BtnTplNotepad.Add_Click({ $TxtCustName.Text = $(if($script:Lang -eq "TR"){Unesc("Not Defteri ile A\u00e7")}else{"Open with Notepad"}); $CmbCustCtx.SelectedIndex = 0; $TxtCustCmd.Text = "$env:SystemRoot\notepad.exe"; $TxtCustArgs.Text = '"%1"'; Update-CustomPreview })
$BtnTplVsCode.Add_Click({
    $TxtCustName.Text = $(if($script:Lang -eq "TR"){Unesc("VS Code ile A\u00e7")}else{"Open with VS Code"})
    $CmbCustCtx.SelectedIndex = 2
    $vsc = @("$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe", "$env:ProgramFiles\Microsoft VS Code\Code.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
    $TxtCustCmd.Text = if ($vsc) { $vsc } else { "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe" }
    $TxtCustArgs.Text = '"%V"'
    Update-CustomPreview
})
$BtnTplPsAdmin.Add_Click({ $TxtCustName.Text = $(if($script:Lang -eq "TR"){Unesc("PowerShell A\u00e7")}else{"Open PowerShell"});      $CmbCustCtx.SelectedIndex = 2; $TxtCustCmd.Text = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"; $TxtCustArgs.Text = '-NoExit -Command "Set-Location -LiteralPath ''%V''"'; Update-CustomPreview })
$BtnTplCalc.Add_Click({    $TxtCustName.Text = $(if($script:Lang -eq "TR"){"Hesap Makinesi"}else{"Calculator"});                      $CmbCustCtx.SelectedIndex = 3; $TxtCustCmd.Text = "$env:SystemRoot\System32\calc.exe"; $TxtCustArgs.Text = ""; Update-CustomPreview })

$BtnBrowseExe.Add_Click({
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Filter = "Uygulama (*.exe;*.bat;*.cmd;*.ps1)|*.exe;*.bat;*.cmd;*.ps1|All (*.*)|*.*"
    if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $TxtCustCmd.Text = $ofd.FileName }
})
$BtnAddCustom.Add_Click({
    $name = $TxtCustName.Text.Trim()
    $cmd  = $TxtCustCmd.Text.Trim()
    $args = $TxtCustArgs.Text.Trim()
    if (-not $name -or -not $cmd) { Write-Log "Lutfen menu adini ve programi secin." "WARN"; return }
    $subList = @("*","Directory","Directory\Background","DesktopBackground")
    $sub = $subList[[Math]::Max(0, $CmbCustCtx.SelectedIndex)]
    $safeKey = "ASTR_Custom_" + ($name -replace '[^A-Za-z0-9_]','_') + "_" + ([guid]::NewGuid().ToString().Substring(0,4))
    $regPath = "HKCU:\Software\Classes\$sub\shell\$safeKey"
    try {
        New-Item -Path "$regPath\command" -Force | Out-Null
        Set-ItemProperty -Path $regPath -Name "(default)" -Value $name
        if (Test-Path $cmd) { Set-ItemProperty -Path $regPath -Name "Icon" -Value "`"$cmd`",0" }
        if ($ChkCustShift.IsChecked) { Set-ItemProperty -Path $regPath -Name "Extended" -Value "" }
        $fullCmd = if ($args) { "`"$cmd`" $args" } else { "`"$cmd`"" }
        Set-ItemProperty -Path "$regPath\command" -Name "(default)" -Value $fullCmd
        Add-UndoEntry "AddCustomKey" $name $regPath "(key)" $false $null
        Write-Log ((Unesc("\u00d6zel k\u0131sayol eklendi:")) + " $name") "OK"
        $TxtCustName.Text = ""; $TxtCustCmd.Text = ""; Update-CustomPreview
        Invoke-AsyncRegistryScan $TxtExt.Text
    } catch { Write-Log "Ozel kisayol hatasi: $($_.Exception.Message)" "ERR" }
})

# Profil Yedekleme & Geri Yukleme (JSON)
$BtnExportProf.Add_Click({
    $sfd = New-Object System.Windows.Forms.SaveFileDialog
    $sfd.Filter = "ASTR Profile (*.json)|*.json"
    $sfd.FileName = "ASTR_ContextLab_Yedek.json"
    if ($sfd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $blocked = @()
    if (Test-Path $script:BlockedKey) {
        $pr = Get-ItemProperty $script:BlockedKey -ErrorAction SilentlyContinue
        if ($pr) {
            foreach ($p in $pr.PSObject.Properties) {
                if ($p.Name -match '^\{[0-9A-Fa-f-]+\}$') { $blocked += @{ Clsid = $p.Name; Name = [string]$p.Value } }
            }
        }
    }
    $prof = @{
        Tool        = "ASTR ContextLab v3.3"
        ClassicMenu = [bool]$ChkClassic.IsChecked
        GroupMenu   = [bool]$ChkGroupMenu.IsChecked
        Presets     = @{ TakeOwn = [bool]$ChkTakeOwn.IsChecked; Sha256 = [bool]$ChkSha256.IsChecked; Terminal = [bool]$ChkTerminal.IsChecked; CopyPath = [bool]$ChkCopyPath.IsChecked }
        BlockedCom  = $blocked
    }
    [System.IO.File]::WriteAllText($sfd.FileName, ($prof | ConvertTo-Json -Depth 4), $script:Utf8NoBom)
    Write-Log "Ayarlar yedeklendi: $($sfd.FileName)" "OK"
})

$BtnImportProf.Add_Click({
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Filter = "ASTR Profile (*.json)|*.json"
    if ($ofd.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    try {
        $prof = [System.IO.File]::ReadAllText($ofd.FileName, $script:Utf8NoBom) | ConvertFrom-Json
        $ChkClassic.IsChecked = [bool]$prof.ClassicMenu; Set-ClassicMenu ([bool]$prof.ClassicMenu) $true
        $ChkGroupMenu.IsChecked = [bool]$prof.GroupMenu
        if ($prof.Presets) {
            $ChkTakeOwn.IsChecked  = [bool]$prof.Presets.TakeOwn
            $ChkSha256.IsChecked   = [bool]$prof.Presets.Sha256
            $ChkTerminal.IsChecked = [bool]$prof.Presets.Terminal
            $ChkCopyPath.IsChecked = [bool]$prof.Presets.CopyPath
            Sync-Presets $true
        }
        if ($prof.BlockedCom) {
            if (-not (Test-Path $script:BlockedKey)) { New-Item -Path $script:BlockedKey -Force | Out-Null }
            $bList = if ($prof.BlockedCom -is [System.Array]) { $prof.BlockedCom } else { @($prof.BlockedCom) }
            foreach ($b in $bList) {
                if ($b -and $b.Clsid) { Set-ItemProperty -Path $script:BlockedKey -Name $b.Clsid -Value $b.Name -Force }
            }
            Set-ExplorerPending $true
        }
        Write-Log "Yedek yuklendi: $($ofd.FileName)" "OK"
        Invoke-AsyncRegistryScan $TxtExt.Text
    } catch { Write-Log "Yedek yukleme hatasi: $($_.Exception.Message)" "ERR" }
})

# Undo & Log
$BtnUndoSel.Add_Click({
    $sel = $GridUndo.SelectedItem
    if ($sel -and (Invoke-UndoEntry $sel)) { Invoke-AsyncRegistryScan $TxtExt.Text }
})
$BtnUndoAll.Add_Click({
    if ($script:UndoItems.Count -eq 0) { Write-Log "Geri alinacak degisiklik yok." "INFO"; return }
    $ans = [System.Windows.MessageBox]::Show("Kayitli $($script:UndoItems.Count) degisikligin tamami geri alinarak sistem ilk haline dondurulsun mu?", "Her Seyi Ilk Haline Dondur", "YesNo", "Question")
    if ($ans -ne "Yes") { return }
    foreach ($it in @($script:UndoItems)) { Invoke-UndoEntry $it | Out-Null }
    Invoke-AsyncRegistryScan $TxtExt.Text
    if ($script:PendingRestart) {
        if ([System.Windows.MessageBox]::Show("Degisikliklerin hemen gorunmesi icin masaustu yenilensin mi?", "ASTR ContextLab v3.3", "YesNo", "Question") -eq "Yes") {
            Restart-ExplorerSafe
        }
    }
})
$BtnUndoLastAction.Add_Click({
    if ($script:UndoItems.Count -gt 0 -and (Invoke-UndoEntry $script:UndoItems[0])) { Invoke-AsyncRegistryScan $TxtExt.Text }
})
$BtnClearLog.Add_Click({ $TxtLog.Clear() })
$BtnToggleLog.Add_Click({
    $script:LogCollapsed = -not $script:LogCollapsed
    $TxtLog.Visibility = if ($script:LogCollapsed) { "Collapsed" } else { "Visible" }
    $L = $script:Dict[$script:Lang]
    $BtnToggleLog.Content = if ($script:LogCollapsed) { $L.BtnLogExpand } else { $L.BtnLogCollapse }
})

# Klavye Kisayollari
$window.Add_KeyDown({
    param($s, $e)
    if ($e.Key -eq [System.Windows.Input.Key]::F -and [System.Windows.Input.Keyboard]::Modifiers -eq [System.Windows.Input.ModifierKeys]::Control) {
        Select-NavPage 0; $TxtSearch.Focus()
    } elseif ($e.Key -eq [System.Windows.Input.Key]::F5) {
        Invoke-AsyncRegistryScan $TxtExt.Text
    } elseif ($e.Key -eq [System.Windows.Input.Key]::Escape -and $TxtSearch.Text) {
        $TxtSearch.Text = ""
    }
})

function Check-GitHubUpdate {
    try {
        $psUpd = [powershell]::Create()
        [void]$psUpd.AddScript({
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                $req = [System.Net.HttpWebRequest]::Create("https://raw.githubusercontent.com/creapony/astr-contextlab/main/contextlab.ps1")
                $req.Timeout = 4000
                $req.ReadWriteTimeout = 4000
                $req.UserAgent = "ASTR-ContextLab/3.3"
                $resp = $req.GetResponse()
                $sr = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
                $buf = New-Object char[] 512
                $read = $sr.Read($buf, 0, 512)
                $sr.Close(); $resp.Close()
                $head = New-Object string($buf, 0, $read)
                if ($head -match '#\s*VERSION:\s*([0-9.]+)') { return $matches[1] }
            } catch {}
            return ""
        })
        $arUpd = $psUpd.BeginInvoke()
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(250)
        $timer.Add_Tick({
            if ($arUpd.IsCompleted) {
                $timer.Stop()
                try {
                    $remoteVer = [string]($psUpd.EndInvoke($arUpd)[0])
                    if ($remoteVer -and ([version]$remoteVer -gt [version]"3.3")) {
                        $BtnVersionNotes.Content = "v3.3 -> v$remoteVer!"
                        $BtnVersionNotes.Background = New-Brush "#166534"
                        Write-Log "Yeni surum mevcut: v$remoteVer (GitHub)!" "OK"
                    }
                } catch {}
                finally { try { $psUpd.Dispose() } catch {} }
            }
        }.GetNewClosure())
        $timer.Start()
    } catch {}
}

# ==============================================================================
# 8. BASLATMA
# ==============================================================================
Set-Trace "[8/9] Undo gunlugu, dil (TR) ve tema (Turkey) uygulaniyor..."
Load-UndoLog
$GridUndo.ItemsSource = $script:UndoItems
Set-Language "TR"
Apply-AppTheme "Turkey"
Set-Trace "[8/9] Dil ve tema tamamlandi."
$window.Add_ContentRendered({ Check-GitHubUpdate; Invoke-AsyncRegistryScan })
Write-Log (Unesc("ASTR ContextLab v3.3 (by Ahmet Seval) haz\u0131r.")) "OK"
[System.Windows.Threading.Dispatcher]::CurrentDispatcher.add_UnhandledException({
    param($sender, $e)
    Write-CrashReport $e.Exception "WPF_DispatcherUnhandledException"
    $e.Handled = $true
})
Set-Trace "[9/9] Pencere aciliyor (ShowDialog)..."
$window.ShowDialog() | Out-Null
Set-Trace "[EXIT] Pencere normal sekilde kapatildi."

} catch {
    Write-CrashReport $_ $script:CurrentStage
    exit 1
}
