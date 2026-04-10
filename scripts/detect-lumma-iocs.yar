/*
 * YARA Rules for Lumma Stealer (LummaC2) Detection
 * Author: KONDOR DEV SECURITY CORP
 * Date: April 2026
 * Reference: https://github.com/KONDORDEVSECURITYCORP/lumma-stealer-tactics-impact-and-defense-strategies
 */

rule LummaC2_Stealer_Core {
    meta:
        description = "Detects LummaC2 Stealer core binary based on known strings and patterns"
        author = "KONDOR DEV SECURITY CORP"
        date = "2026-04"
        severity = "critical"
        malware_family = "LummaC2"
        mitre_attack = "T1555.003, T1041, T1055"

    strings:
        // String obfuscation marker
        $obf_marker = "edx765" ascii

        // C2 endpoints
        $c2_sawo = "/sawo" ascii
        $c2_sock = "/c2sock" ascii

        // User-Agent
        $ua_tesla = "Tesla Browser" ascii wide

        // Function names (from source analysis)
        $func_resolve = "ResolveTheHash" ascii
        $func_tras = "TrasStrings" ascii
        $func_extract = "ExtractUserData" ascii
        $func_firefox = "ExtractFirefoxProfileData" ascii
        $func_send = "ProcessAndSendData" ascii

        // Browser paths
        $path_chrome = "\\Google\\Chrome\\User Data\\" ascii wide
        $path_edge = "\\Microsoft\\Edge\\User Data\\" ascii wide
        $path_brave = "\\BraveSoftware\\Brave-Browser\\User Data\\" ascii wide
        $path_firefox = "\\Mozilla\\Firefox\\Profiles\\" ascii wide
        $path_opera = "\\Opera Software\\Opera Stable\\" ascii wide

        // Credential files
        $file_login = "Login Data" ascii wide
        $file_key4 = "key4.db" ascii wide
        $file_logins = "logins.json" ascii wide
        $file_cookies = "cookies.sqlite" ascii wide

        // Extension settings path
        $ext_settings = "Local Extension Settings" ascii wide

        // Wallet paths
        $wallet_electrum = "\\Electrum\\" ascii wide
        $wallet_eth = "\\Ethereum\\keystore\\" ascii wide
        $wallet_binance = "\\Binance\\" ascii wide
        $wallet_exodus = "\\Exodus\\" ascii wide
        $wallet_atomic = "\\atomic\\" ascii wide

        // Targeted files
        $target_seed = "seed.txt" ascii wide
        $target_pass = "pass.txt" ascii wide
        $target_wallet = "wallet.txt" ascii wide
        $target_ledger = "ledger.txt" ascii wide
        $target_trezor = "trezor.txt" ascii wide
        $target_metamask = "metamask.txt" ascii wide

        // Anti-debug
        $antidebug1 = "IsDebuggerPresent" ascii
        $antidebug2 = "OLLYDBG" ascii wide
        $antidebug3 = "GBDYLLO" ascii wide

        // Anti-VM
        $antivm1 = "VBOX" ascii wide
        $antivm2 = "\\Software\\Wine" ascii wide

    condition:
        uint16(0) == 0x5A4D and filesize < 10MB and
        (
            // Core detection: obfuscation marker + C2 endpoint
            ($obf_marker and any of ($c2_*)) or

            // Function-based detection
            (2 of ($func_*)) or

            // Browser extraction pattern
            (3 of ($path_*) and 2 of ($file_*) and $ext_settings) or

            // Wallet targeting pattern
            (3 of ($wallet_*) and 2 of ($target_*)) or

            // Anti-analysis + network indicators
            (2 of ($antidebug*) and any of ($antivm*) and any of ($c2_*)) or

            // Combined behavioral pattern
            (2 of ($path_*) and 2 of ($wallet_*) and any of ($c2_*))
        )
}

rule LummaC2_PureCrypter_Loader {
    meta:
        description = "Detects Pure Crypter loader used with LummaC2 Stealer"
        author = "KONDOR DEV SECURITY CORP"
        date = "2026-04"
        severity = "high"
        malware_family = "PureCrypter/LummaC2"

    strings:
        $ua = "Tesla Browser" ascii wide
        $dotnet1 = "_CorExeMain" ascii
        $dotnet2 = "mscoree.dll" ascii
        $proc_hollow1 = "NtUnmapViewOfSection" ascii
        $proc_hollow2 = "VirtualAllocEx" ascii
        $proc_hollow3 = "WriteProcessMemory" ascii
        $proc_hollow4 = "ResumeThread" ascii
        $create_suspended = { 04 00 00 00 } // CREATE_SUSPENDED flag

    condition:
        uint16(0) == 0x5A4D and
        all of ($dotnet*) and
        $ua and
        3 of ($proc_hollow*)
}

rule LummaC2_Stealer_SCIF_Loader {
    meta:
        description = "Detects LummaC2 .scif loader files"
        author = "KONDOR DEV SECURITY CORP"
        date = "2026-04"
        severity = "high"
        malware_family = "LummaC2"

    strings:
        $path = "\\Users\\Public\\Libraries\\" ascii wide
        $ext = ".scif" ascii wide

    condition:
        all of them
}

rule LummaC2_Network_Exfiltration {
    meta:
        description = "Detects LummaC2 network exfiltration patterns in PCAP/memory"
        author = "KONDOR DEV SECURITY CORP"
        date = "2026-04"
        severity = "critical"

    strings:
        $post = "POST /sawo" ascii
        $post2 = "POST /c2sock" ascii
        $ct_multi = "multipart/form-data" ascii
        $field_hwid = "name=\"hwid\"" ascii
        $field_pid = "name=\"pid\"" ascii
        $field_lid = "name=\"lid\"" ascii
        $su_tld = /[a-z]{5,10}\.su/ ascii

    condition:
        (any of ($post*) and $ct_multi and 2 of ($field_*)) or
        (any of ($post*) and $su_tld)
}
