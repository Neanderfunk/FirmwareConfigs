-- image-customization.lua fuer Freifunk im Neanderland, Gluon v2026.1.x

features {
    'autoupdater',
    'ebtables',
    'ebtables-filter-multicast',
    'ebtables-filter-ra-dhcp',
    'ebtables-limit-arp',
    'ebtables-source-filter',
    'mesh-batman-adv-15',
    -- Tunneldigger ist seit Gluon 2025.1 kein Feature mehr (#3109): das Paket
    -- ff-mesh-vpn-tunneldigger (community) unten, dazu die Config-Mode-Seite.
    'config-mode-mesh-vpn',
    'respondd',
    'status-page',
    'web-advanced',
    'web-wizard',
    'config-mode-geo-location-osm',
    'radv-filterd',
    'radvd',
    'authorized-keys',
    'web-private-wifi',
}


-- Herkunft hinter jedem Paket. Die Feeds und ihre Pins stehen nebenan in
-- "modules":
--
--   gluon             Gluon selbst, gluon/package/
--   gluon-packages    Feed "gluon"        freifunk-gluon/packages
--   community         Feed "community"    freifunk-gluon/community-packages
--   neanderfunk       Feed "neanderfunk"  Neanderfunk/packages
--   openwrt           OpenWrt-Basis
--   openwrt-packages  OpenWrt-Feed "packages"
--
-- Vorsicht: der Namensvorsatz sagt nichts ueber den Feed.
-- Die ffac-Pakete liegen seit 2025.1 alle in den community-packages, einen
-- eigenen ffac-Feed gibt es nicht mehr.
packages {
    'ff-mesh-vpn-tunneldigger',           -- community (ersetzt das Feature mesh-vpn-tunneldigger)
    'gluon-ebtables-filter-ra-dhcp',      -- gluon
    'respondd-module-airtime',            -- gluon-packages
    'iwinfo',                             -- openwrt
    -- Bewusst kein haveged mehr: Entropie liefert urngd (seit OpenWrt 23.05),
    -- und der Kernel (seit 5.15, heute 6.12) initialisiert seinen CRNG auch
    -- ohne Hilfe. haveged kostete ~1,6 MB RSS (WDR3600), auf 64-MB-Geraeten
    -- zu viel.
    'socat',                              -- openwrt-packages
    'wireless-tools', 			  -- openwrt-packages
    'kmod-sched',                         -- openwrt, fuer socat
    'libc',                               -- openwrt, fuer socat
    'libpthread',                         -- openwrt, fuer socat
    'librt',                              -- openwrt, fuer socat
    'neanderfunk-weeklyreboot',           -- neanderfunk
    'neanderfunk-hotfix',                 -- neanderfunk
    'neanderfunk-linkcheck',              -- neanderfunk (wieder aktiv, Bugs 2026-09-06 behoben)
    'neanderfunk-txpowerfix',             -- neanderfunk
    'neanderfunk-preserve-wifichannel',   -- neanderfunk (ohne das Paket wirkt wifi24.preserve_channels der site.conf nicht)
    'neanderfunk-banner',                 -- neanderfunk
    'neanderfunk-migrate-updatebranch',   -- neanderfunk
    'neanderfunk-wifi-blackout',          -- neanderfunk (war eulenfunk-ath9kblackout)
    'neanderfunk-ssid-changer',           -- neanderfunk
    'neanderfunk-nodeplacer',             -- neanderfunk
    'neanderfunk-button-bind',            -- neanderfunk (Fork von ffffm-button-bind, Konflikt deklariert)
    'neanderfunk-node-whisperer',         -- neanderfunk (Fork von ffda-node-whisperer, Konflikt deklariert)
    'neanderfunk-ap-timer',               -- neanderfunk (ff-ap-timer + ff-web-ap-timer, Konflikt deklariert)
    'neanderfunk-respondd',               -- neanderfunk (respondd: Hardware, Radios, Offline-SSID, Ethernet; C)
    'neanderfunk-status-page',            -- neanderfunk (Uebersetzungen der Neanderfunk-Zeilen der Statusseite; gluon-patches-packages statuspage-i18n)
    -- Config-Mode auf einer Seite, neues Theme. Das Theme-Paket liefert wie
    -- gluon-config-mode-theme view/theme/layout.html (PROVIDES), deshalb muss
    -- Gluons Theme raus, sonst bricht apk den Image-Bau ab. Zurueck zum
    -- alten Config-Mode: beide Zeilen entfernen.
    '-gluon-config-mode-theme',           -- gluon
    'neanderfunk-setup-mode',             -- neanderfunk (zieht neanderfunk-config-mode-theme)
    'neanderfunk-setup-wifi',             -- neanderfunk (Setup-WLAN, site.conf setup_mode.wifi; ohne Funk wirkungslos)
    'neanderfunk-legacy-migrate',         -- neanderfunk (grosse Spruenge auf 2025.1 ab Gluon 2015.1; x86: LAN/WAN an die Karte gebunden)
    'neanderfunk-default-hostname',       -- neanderfunk (Vorgabe-Hostname <Praefix><Modell>-<4 Stellen node_id>; braucht gluon-patches-packages hostname/default-hostname)
    'neanderfunk-domain-from-legacy',     -- neanderfunk (nur Multi-Domain: alte Domain beim ersten Upgrade von Single-Domain erkennen; ohne /lib/gluon/domains wirkungslos)
    'neanderfunk-port-roles',             -- neanderfunk (Config-Mode-Seite "Ports": Rolle je Port; greift nur auf Wunsch, sonst Gluons Aufbau)
    'neanderfunk-ddhcpd',                 -- neanderfunk (verteilter DHCP-Server; laeuft nur, wenn die Domain ddhcpd.enabled setzt; nie zusammen mit ffgraz-ddhcpd)
    'neanderfunk-local-dns',              -- neanderfunk (feste Namen der Domain im dnsmasq des Knotens, auch ohne Supernode; nur mit neanderfunk_local_dns in der Domain, 27.12.2026)
    'neanderfunk-domainhelper',           -- neanderfunk (Domain-Hilfen: bridge/follow/island in allen Domains, Ortung nur, wo die Domain neanderfunk_domainhelper.locator setzt, also 25_hvb; adorfer 20.11.2026)
    'ffac-autoupdater-wifi-fallback',     -- community
    'ffbs-collect-debug-info',            -- community
    'ffbs-debugbathosts',                 -- community
}
-- Bewusst NICHT: ffmuc-ipv6-ra-filter. Beim schnellen Wechsel der Supernodes
-- einer Domain bleibt der Filter lange sticky, die Knoten bekommen keinen
-- Kontakt zum neuen Supernode.

-- Ende des Abschnitts fuer alle Geraete

-- Die Karte (karte.neanderfunk.de) liest lowmem_dualradio, lowmem_singleradio,
-- lowflash und usb_wenig_flash (usb-geraete.lua) per Name aus dem Zweig
-- v2025.1.x, nach dem Umstieg aus diesem hier. Umbenennen oder Verschieben nur
-- mit Bescheid an die Karte, sonst bleibt sie beim alten Stand.

-- 64 MB RAM und zwei Radios: RAM-Druck bis zum OOM. Auf dem Archer C25 v1
-- (ath9k + ath10k) bleiben fuer den Datei-Cache rund 3 MB, jeder Cron-Job
-- laedt Lua dann vom Flash (eigene Messung, 12.09.2026). Gluon fuehrt die
-- meisten davon deshalb als broken ("64M ath9k + ath10k", "OOM with 5GHz").
-- Liste aus Gluons Device-Definitionen und der OpenWrt Table of Hardware
-- (RAM, Baender): alle Geraete unserer Targets mit 64 MB und 2 Radios.
-- Archer D50 v1 und WNDR3700 v1/v2 sind bei Gluon nicht 'tiny' und bekaemen
-- sonst tls, wpa3, sqm und usteer.
-- Ausfuehrlich: freifunk-docs lowmem-dualband-64mb-2023.2.md.
local lowmem_dualradio = device({
    'avm-fritz-wlan-repeater-1750e',   -- ath9k + ath10k
    'tp-link-archer-c2-v3',            -- ath9k + ath10k
    'tp-link-archer-c25-v1',           -- ath9k + ath10k
    'tp-link-archer-c58-v1',           -- ath9k + ath10k
    'tp-link-archer-c60-v1',           -- ath9k + ath10k
    'tp-link-archer-d50-v1',           -- ath9k + ath10k
    'tp-link-tl-wr902ac-v1',           -- ath9k + ath10k
    'd-link-dir825b1',                 -- 2x ath9k
    'netgear-wndr3700',                -- 2x ath9k
    'netgear-wndr3700-v2',             -- 2x ath9k
    'avm-fritz-wlan-repeater-300e',    -- 2x ath9k
    'openmesh-om5p',                   -- 2x ath9k
    'tp-link-cpe510-v2',               -- 2x ath9k
    'netgear-r6120',                   -- mt7603 + mt76x2 (ramips-mt76x8, 16 MB Flash)
    'tp-link-archer-c50-v3',           -- mt7603 + mt76x2 (ramips-mt76x8)
    'cudy-wr1000',                     -- mt7603 + mt76x2 (ramips-mt76x8)
    'tp-link-archer-c20i',             -- rt2800soc + mt76x0e (ramips-mt7620)
    -- ergaenzt 11.12.2026 aus der Geraetedatenbank (ram_mb 64, zwei Funkchips):
    'openmesh-om5p-an',  -- ath79-generic
    'mikrotik-routerboard-wap-g-5hact2hnd',  -- ath79-mikrotik
    'tp-link-td-w8980',  -- lantiq-xrx200_legacy, broken
    'asus-rt-ac51u',  -- ramips-mt7620
    'netgear-ex3700',  -- ramips-mt7620
    'netgear-ex6130',  -- ramips-mt7620
    'tp-link-archer-c2-v1',  -- ramips-mt7620
    'tp-link-archer-c20-v1',  -- ramips-mt7620
    'tp-link-archer-c50-v1',  -- ramips-mt7620
    'netgear-ex6150',  -- ramips-mt7621
    'netgear-r6020',  -- ramips-mt76x8
    'ravpower-rp-wd009',  -- ramips-mt76x8
    'tp-link-archer-c20-v4',  -- ramips-mt76x8
    'tp-link-archer-c20-v5',  -- ramips-mt76x8
    'tp-link-archer-c50-v4',  -- ramips-mt76x8
    'tp-link-archer-c50-v6-ca-eu-ru',  -- ramips-mt76x8
    'tp-link-re200-v2',  -- ramips-mt76x8
    'tp-link-re200-v3',  -- ramips-mt76x8
    'tp-link-re200-v4',  -- ramips-mt76x8
    'tp-link-tl-wr902ac-v3',  -- ramips-mt76x8
    'tp-link-tl-wr902ac-v4',  -- ramips-mt76x8
    'xiaomi-mi-router-4a-100m-edition',  -- ramips-mt76x8
    'xiaomi-mi-router-4a-100m-international-edition',  -- ramips-mt76x8
    'xiaomi-mi-router-4a-100m-international-edition-v2',  -- ramips-mt76x8
    'xiaomi-mi-ra75',  -- ramips-mt76x8, broken
})

-- Geraete mit 64 MB RAM und nur einem Funkteil. Sie thrashen nicht wie die
-- Dualband-Geraete (77-81 % Speicher, load unter 0,1), sind aber dieselbe
-- Speicherklasse: 134 im Feld, vor allem die 1043-Familie und die CPE210.
-- Quelle der Liste: eigene Erhebung (RAM je Geraet aus den Gluon-Targets und
-- dem OpenWrt-ToH), am 11.12.2026 ergaenzt aus der
-- Geraetedatenbank (ram_mb, wlan_chips; adorfer: alle 64-MB-Geraete
-- einschraenken). Beide Listen decken damit alle gebauten Geraete mit 64 MB
-- ab, die in der Datenbank stehen; neue Geraete mit 64 MB hier nachtragen.
local lowmem_singleradio = device({
    'alfa-network-ap121f',
    'avm-fritz-wlan-repeater-450e',
    'd-link-dap-1330-a1',
    'd-link-dir-505',
    'gl.inet-gl-ar150',
    'gl.inet-gl-usb150',
    'netgear-wnr2200-16m',
    'netgear-wnr2200-8m',
    'onion-omega',
    'openmesh-om2p-hs-v1',
    'openmesh-om2p-hs-v2',
    'openmesh-om2p-hs-v3',
    'openmesh-om2p-hs-v4',
    'openmesh-om2p-lc',
    'openmesh-om2p-v2',
    'openmesh-om2p-v4',
    'plasma-cloud-pa300',
    'teltonika-rut230-v1',
    'tp-link-cpe210-v1',
    'tp-link-cpe210-v2',
    'tp-link-cpe210-v3',
    'tp-link-cpe220-v3',
    'tp-link-tl-wr1043n-v5',
    'tp-link-tl-wr1043nd-v2',
    'tp-link-tl-wr1043nd-v3',
    'tp-link-tl-wr1043nd-v4',
    'tp-link-wbs210-v1',
    'tp-link-wbs210-v2',
    'ubiquiti-nanostation-loco-m-xw',  -- 1x ath9k; deckt den Alias NanoBeam M5 XW mit ab
    'ubiquiti-unifi-ap-outdoor+',
    -- ergaenzt 11.12.2026 aus der Geraetedatenbank (ram_mb 64, ein Funkchip):
    'buffalo-wzr-hp-g300nh-rtl8366s',  -- ath79-generic
    'buffalo-wzr-hp-g450h-wzr-450hp',  -- ath79-generic
    'd-link-dap-1365-a1',  -- ath79-generic
    'gl.inet-6416',  -- ath79-generic
    'openmesh-om2p-v1',  -- ath79-generic
    'plasma-cloud-pa300e',  -- ath79-generic
    'tp-link-cpe510-v1',  -- ath79-generic
    'tp-link-cpe510-v3',  -- ath79-generic
    'tp-link-tl-wr810n-v1',  -- ath79-generic
    'tp-link-tl-wr842n-v3',  -- ath79-generic
    'tp-link-tl-wr2543n-nd',  -- ath79-generic
    'tp-link-wbs510-v1',  -- ath79-generic
    'ubiquiti-nanostation-m-xw',  -- ath79-generic
    'ubiquiti-rocket-m-xm',  -- ath79-generic
    'ubiquiti-unifi-ap',  -- ath79-generic
    'mikrotik-routerboard-951ui-2nd-hap',  -- ath79-mikrotik
    'mikrotik-routerboard-wapr-2nd',  -- ath79-mikrotik
    'mikrotik-routerboard-mapl-2nd',  -- ath79-mikrotik
    'arcadyan-vgv7510kw22',  -- lantiq-xrx200
    'tp-link-td-w8970',  -- lantiq-xrx200_legacy
    'avm-fritz-box-7312',  -- lantiq-xway
    'netgear-dgn3500b',  -- lantiq-xway
    'gl-mt300n',  -- ramips-mt7620
    'nexx-wt3020-8m',  -- ramips-mt7620
    'gl.inet-vixmini',  -- ramips-mt76x8
    'tp-link-tl-mr3020-v3',  -- ramips-mt76x8
    'tp-link-tl-mr3420-v5',  -- ramips-mt76x8
    'tp-link-tl-mr6400-v5',  -- ramips-mt76x8
    'tp-link-tl-wa801nd-v5',  -- ramips-mt76x8
    'tp-link-tl-wr841n-v13',  -- ramips-mt76x8
    'xiaomi-mi-router-4c',  -- ramips-mt76x8
})

local lowmem_64m = lowmem_dualradio or lowmem_singleradio

if lowmem_64m then
    packages {
        -- Komprimierter Swap im RAM (Standard: halber RAM, lzo-rle). Selten
        -- genutzte Seiten der Daemons werden komprimiert, das laesst mehr
        -- Platz fuer den Datei-Cache. Zieht kmod-zram und die busybox-Applets
        -- swapon/mkswap (die dann im ganzen Target mitkommen, wenige kB).
        'zram-swap',                   -- openwrt

        -- procd-ujail raus: Die Sandbox kostet einen zusaetzlichen Prozess je
        -- gejailtem Dienst, am TL-WR1043ND v2 gemessen 3,7 MB RSS fuer
        -- dnsmasq, hostapd und ntpd zusammen. procd startet die Dienste ohne
        -- /sbin/ujail einfach ungejailt. Bewusste Abwaegung (adorfer
        -- 16.09.2026): Haertung gegen Speicher, auf genau den Geraeten, die
        -- sonst ins Thrashing laufen oder taub werden.
        '-procd-ujail',                -- openwrt

        -- node-whisperer raus (adorfer 01.10.2026): am TL-WR1043ND v2 1,5 MB
        -- RSS. usteer ist unten schon fuer alle 64-MB-Geraete ausgenommen.
        '-neanderfunk-node-whisperer', -- neanderfunk
    }
end

-- lowflash: Geraete mit knappem Flash. Zwei Grenzen zaehlen:
-- 1. Factory-Partition (TP-Link safeloader): Archer C6 v2 hatte 5390716 Byte
--    Rootfs bei 5215232 Grenze, kein Image. C7 v4 lag 7560 Byte darunter.
-- 2. Das beschreibbare jffs2-Overlay (Rest der Firmware-Partition): jffs2
--    haelt 192 KB Schreibreserve, Gluon belegt ~96 KB. build.sh warnt unter
--    OVERLAY_WARN_KB (448 KB, check_overlay_headroom).
-- Seit dnsmasq-full ohne DNSSEC (gluon-patches-fixes dnsmasq-no-dnssec, ~480
-- KB squashfs weniger) passt wieder mehr: C6 v2 Overlay 768 KB mit allen
-- Kuerzungen (26093016bro). Deshalb nur noch sqm weg (tc-tiny, cake, ifb,
-- sqm-scripts, ~146 KB); tls (~109 KB) und sftp (~47 KB) sind zurueck,
-- geschaetzt ~580-640 KB Overlay. sqm wieder rein erst, wenn Test E der
-- Abnahme ~450 KB Overlay im Betrieb bestaetigt (adorfer 30.09.2026: Klasse
-- behalten, Einschraenkungen nur so weit noetig).
-- Reihenfolge bei Engpass (adorfer 30.09.2026): zuerst Wartungskomfort,
-- zuletzt, was den Nutzenden zugute kommt. Also streichen in dieser Folge:
-- sqm (~146 KB), sftp (~47 KB), tls (~109 KB), der Paketmanager (opkg
-- ~47 KB, apk ist groesser), und erst danach usteer (~25 KB) oder wpa3 (damit
-- auch OWE).
-- C6 v2 ist seit Gluon 2026.1 'tiny' und verliert damit die ersten vier von
-- selbst; wpa3 und usteer behaelt er ueber tiny_genug_ram.
local lowflash = device({
    'tp-link-archer-c6-v2-eu-ru-jp',   -- ath79, safeloader
    'tp-link-archer-c7-v4',            -- ath79, safeloader
})

-- Seit Gluon 2026.1 'tiny' wegen des Flashs, aber mit 128 MB RAM. Sie hatten
-- unter 2025.1 WPA3, OWE und usteer und behalten sie, siehe Reihenfolge oben.
-- Gebaut mit 26122515bro: CPE710 v2 passt, C6 v2 hat 384 KB Overlay (unter
-- OVERLAY_WARN_KB). Am Geraet gelesen (29.12.2026, zwei Stueck): davon sind 112 KB
-- frei, der Rest ist Reserve von jffs2 (3 Bloecke, 192 KB) und Einstellungen.
-- GRENZE (29.12.2026): Bleiben am C6 v2 weniger als 100 KB frei, faellt dort
-- wpa3 weg, damit auch OWE (232 KB). Ein Block sind 64 KB, also gilt das,
-- sobald die Overlay-Pruefung im Bau weniger als 384 KB meldet.
local tiny_genug_ram = device({
    'tp-link-archer-c6-v2-eu-ru-jp',
    'tp-link-cpe710-v2',
})

if tiny_genug_ram then
    features {
        'wireless-encryption-wpa3',
    }
    packages {
        'ffda-gluon-usteer',              -- community
    }
end

-- Zu wenig Overlay fuer alles: Mit 2026.1 blieben im Probebau 26122502bro nur
-- 280 KB (UniFi AP, Rocket M XM; Rocket M als Key-Image 216 KB) bzw. 384 KB
-- (NanoStation M XW), unter OVERLAY_WARN_KB. Hier fallen Paketmanager und tls
-- weg, sqm und sftp bleiben. Abweichung von der Reihenfolge oben (25.12.2026):
-- Beide zusammen machen auch libmbedtls ueberfluessig (die Geraete haben kein
-- wpa3) und bringen weit mehr als sqm und sftp.
-- apk so abwaehlen, wie Gluon es fuer 'tiny' tut (scripts/target_config_lib.lua).
-- Folge: kein Nachinstallieren von Paketen, kein https vom Knoten aus. Der
-- Autoupdater braucht beides nicht.
-- Ergebnis im Lauf 26122515bro: UniFi AP 728 KB (Key 664), Rocket M XM 664 KB,
-- NanoStation M XW 768 KB.
local wenig_overlay = device({
    'ubiquiti-unifi-ap',               -- ath79, 8 MB Flash
    'ubiquiti-rocket-m-xm',            -- ath79, 8 MB Flash
    'ubiquiti-nanostation-m-xw',       -- ath79, 8 MB Flash
})

-- Knappes Overlay (448 bis 576 KB im Lauf 26122905sta): hier faellt nur der
-- Paketmanager weg (29.12.2026). Das bringt rund 128 KB (gemessen am UniFi AP)
-- und niemand kann das Overlay mit Paketen fuellen. tls bleibt.
local ohne_apk = device({
    'd-link-dir-505',                  -- ath79, 8 MB Flash
    'librerouter-v1',                  -- ath79
    'tp-link-tl-wdr3500-v1',           -- ath79, 8 MB Flash
    'tp-link-tl-wdr3600-v1',           -- ath79, 8 MB Flash
    'tp-link-tl-wdr4300-v1',           -- ath79, 8 MB Flash
    'ubiquiti-nanostation-loco-m-xw',  -- ath79, 8 MB Flash
})

if wenig_overlay or ohne_apk then
    packages {
        '-apk-mbedtls',                -- openwrt
        '-apk',                        -- openwrt
    }
end

if not device_class('tiny') and not lowmem_dualradio then
    features {
        'web-cellular',
    }
    if not wenig_overlay then
        features {
            'tls',
        }
    end
    -- wpa3 nur mit genug RAM (adorfer 01.10.2026): ohne das Feature richtet
    -- Gluon kein OWE-BSS ein (device_supports_mfp), und das zweite BSS je
    -- Radio kostet auf 64-MB-Geraeten RAM, den sie nicht haben. Ohne wpa3
    -- kommt hostapd-mini statt wpad-mbedtls, das spart zusaetzlich. Folge:
    -- kein WPA3 fuers private WLAN auf lowmem_singleradio; unter 2023.2
    -- hatten sie es noch.
    -- usteer ebenso nur mit genug RAM (adorfer 01.10.2026): usteerd am
    -- TL-WR1043ND v2 1,3 MB RSS.
    if not lowmem_singleradio then
        features {
            'wireless-encryption-wpa3',
        }
        packages {
            'ffda-gluon-usteer',          -- community
        }
    end
    packages {
        'openssh-sftp-server',
    }
    if not lowflash then
        features {
            'mesh-vpn-sqm',
        }
    end
end

if device({
        'zte-mf281',
        'gl.inet-gl-xe300',
        'gl.inet-gl-ap1300',
        'zte-mf289f',
        'zte-mf286r',
        'wavlink-ws-wn572hp3-4g',
        'tp-link-tl-mr6400-v5',
    }) then
    features {
        'web-cellular',
    }
    packages {
        'ffac-web-private-wan-dhcp',      -- community
    }
end

pkgs_usb = {
    'usbutils',                          -- openwrt-packages
}

pkgs_hid = {
    'kmod-usb-hid',
    'kmod-hid-generic',
}

pkgs_usb_serial = {
    'kmod-usb-serial',
    'kmod-usb-serial-ch341',  -- /dev/ttyUSB*, guenstige Wandler und LoRa-Boards (28.12.2026)
    'kmod-usb-serial-cp210x', -- /dev/ttyUSB*, viele LoRa-Boards (28.12.2026)
    'kmod-usb-serial-ftdi',
    'kmod-usb-serial-pl2303',
    'kmod-usb-acm',         -- /dev/ttyACM*, etwa LoRa-Boards; kaeme auch ueber ffac-update-location-gps, hier ausdruecklich (28.12.2026)
}

pkgs_usb_storage = {
    'block-mount',
    'blkid',
    'kmod-fs-ext4',
    'kmod-fs-ntfs3',        -- ersetzt kmod-fs-ntfs, das es mit Kernel 6.12 nicht mehr gibt
    'kmod-fs-vfat',
    'kmod-usb-storage',
    'kmod-usb-storage-extras',-- Kartenleser
    'kmod-usb-storage-uas', -- USB Attached SCSI (UAS/UASP)
    'kmod-nls-base',
    'kmod-nls-cp1250',      -- NLS Codepage 1250 (Osteuropa)
    'kmod-nls-cp437',       -- NLS Codepage 437 (USA, Kanada)
    'kmod-nls-cp850',       -- NLS Codepage 850 (Westeuropa)
    'kmod-nls-cp852',       -- NLS Codepage 852 (Mitteleuropa)
    'kmod-nls-iso8859-1',   -- NLS ISO 8859-1 (Latin 1)
    'kmod-nls-iso8859-13',  -- NLS ISO 8859-13 (Latin 7, Baltikum)
    'kmod-nls-iso8859-15',  -- NLS ISO 8859-15 (Latin 9)
    'kmod-nls-iso8859-2',   -- NLS ISO 8859-2 (Latin 2)
    'kmod-nls-utf8',        -- NLS UTF-8
}

pkgs_usb_net = {
    'kmod-mii',
    'kmod-usb-net',
    'kmod-usb-net-asix',
    'kmod-usb-net-asix-ax88179',
    'kmod-usb-net-cdc-eem',
    'kmod-usb-net-cdc-ether',
    'kmod-usb-net-cdc-ncm', -- zog bis OpenWrt 24.10 rtl8152 mit; Adapter mit AX88179B u. a. (Gluon #3859)
    'kmod-usb-net-cdc-subset',
    'kmod-usb-net-dm9601-ether',
    'kmod-usb-net-hso',
    'kmod-usb-net-ipheth',
    'kmod-usb-net-mcs7830',
    'kmod-usb-net-pegasus',
    'kmod-usb-net-rndis',
    'kmod-usb-net-rtl8152',
    'kmod-usb-net-smsc95xx',
    'kmod-usb-net-sr9700',  -- 0fe6:9700, als "DM9601" verkauft; dm9601 kennt nur 0fe6:8101
}

pkgs_pci = {
    'pciutils',                          -- openwrt-packages
    'kmod-bnx2', -- Broadcom NetExtreme BCM5706/5708/5709/5716
}

-- USB nur auf Geraeten mit USB-Port und genug Flash (adorfer 01.10.2026,
-- Flash-Regel 11.12.2026). Frueher stand hier "include_usb = true" mit
-- Ausnahmelisten (Muster aus ffac/Eulenfunk); damit bekamen mt7621, filogic,
-- ipq40xx & Co. USB-Treiber und die Config-Mode-Seite fuer USB-WAN auch ohne
-- Port (Mi Router 4A, WR3000, M60, NWA50AX ...), und die Ausnahmelisten fuer
-- ath79, mt76x8 und mt7620 nahmen auch Geraeten mit 16 MB und mehr den
-- USB-Teil (UniFi AC Pro, WNDR3800, Buffalo mit 32 MB ...).
-- usb-geraete.lua erzeugt scripts/usb-geraete.py aus OpenWrt und liefert zwei
-- Listen: usb_port (Profilpakete und Device-Tree) und usb_wenig_flash (davon
-- die Geraete mit IMAGE_SIZE unter 10 MB, also 8-MB-Flash). Zeile 2 traegt den
-- Stand (Gluon, OpenWrt-Pin, gluon-patches-hardware); prepare.sh vergleicht
-- ihn bei jedem Bau und erzeugt die Liste neu, wenn er nicht passt. Meldet
-- der Bau das, die Fassung hier nachziehen (Diff zeigt, wer USB gewinnt oder
-- verliert). lowflash (oben) bleibt zusaetzlich aussen vor: dort ist die
-- Factory-Partition knapp, nicht IMAGE_SIZE. lowmem_64m ebenso (adorfer
-- 11.12.2026): auf 64-MB-Geraeten wie dem R6120 hat USB keinen sinnvollen
-- Einsatz, die autoladenden Module kosten nur RAM.
-- x86 und armsr (auch VMs), bcm27xx, rockchip, mvebu, sunxi und kirkwood
-- haben den USB-Host im Kernel und ihren Device-Tree nur im Kernel; dort
-- entscheidet das Target, nicht die Liste.
local usb_port, usb_wenig_flash = include('usb-geraete.lua')
include_usb = target('x86') or target('armsr') or target('bcm27xx')
    or target('rockchip') or target('mvebu') or target('sunxi')
    or target('kirkwood')
    or (usb_port and not usb_wenig_flash and not lowflash and not lowmem_64m)

if include_usb then
    packages(pkgs_usb)
    packages(pkgs_usb_net)
    packages(pkgs_usb_serial)
    packages(pkgs_usb_storage)
    packages {'ffka-gluon-web-usb-wan-hotplug', 'ffac-update-location-gps'}  -- beide community
end

-- Shoutbox (29.12.2026): Router ab 256 MB RAM, auch ohne USB und ohne
-- MeshCore-Modul, dazu fuenf Modelle mit 128 MB, USB und sparsamem WLAN (nur
-- ath9k). Bedarf im schlimmsten Fall rund 8 MB, ab Werk ausgeschaltet. Den
-- Treiber fuer das Modul bringt pkgs_usb_serial oben mit.
-- Zum Erproben nur in broken-Bauten im Image: build.sh setzt in allen
-- Vorlagen den Branch der sites-Datei fuer das Wort unten ein. Bei stable
-- liegt sie nur im Paketfeed und laesst sich mit apk nachinstallieren
-- (feed_packages, gluon-patches-fixes build/feed-packages). Fuer stable die
-- Abfrage streichen, wenn das Paket freigegeben ist.
-- Targets, auf denen jedes unserer Geraete mindestens 256 MB hat, stehen
-- ganz da, sonst die Modelle (Geraetedatenbank und Device-Tree).
local nur_broken = 'RELBRANCH' == 'broken'
local shoutbox = target('mediatek') or target('qualcommax')
    or target('ipq40xx', 'generic') or target('ipq806x')
    or target('mpc85xx', 'p1020') or target('rockchip')
    or target('bcm27xx', 'bcm2710') or target('bcm27xx', 'bcm2711')
    or target('x86', '64')
    or device({
        -- ath79
        'd-link-dap-2680-a1',
        'd-link-dap-2695-a1',
        'extreme-networks-ws-ap3805i',
        'zyxel-nbg6716',
        -- ipq40xx-mikrotik
        'mikrotik-sxtsq-5-ac-rbsxtsqg-5acd',
        -- mpc85xx-p1010
        'enterasys-ws-ap3715i',
        -- ramips-mt7621
        'asus-rt-ax53u',
        'cudy-m1800',
        'cudy-x6-v1',
        'cudy-x6-v2',
        'd-link-covr-x1860-a1',
        'd-link-dap-x1860-a1',
        'genexis-pulse-ex400',
        'gl.inet-gl-mt1300',
        'mikrotik-routerboard-750gr3',
        'netgear-eax12',
        'netgear-wax202',
        'tp-link-eap613-v1',
        'totolink-x5000r',
        'ubiquiti-edgerouter-x-ka',
        'ubiquiti-edgerouter-x-sfp-ka',
        'ubiquiti-unifi-6-lite',
        'xiaomi-mi-router-3g',
        'zbtlink-zbt-wg3526-16m',
        'zbtlink-zbt-wg3526-32m',
        'zyxel-nwa50ax',
        'zyxel-nwa55axe',
        'zyxel-wsm20',
        -- 128 MB RAM
        'avm-fritz-box-7360-v2',
        'avm-fritz-box-7362-sl',
        'gl.inet-gl-ar300m-nor',
        'gl.inet-gl-xe300',
        'netgear-wndr3800',
    })

if shoutbox then
    if nur_broken then
        packages {'neanderfunk-shoutbox'}
    else
        feed_packages {'neanderfunk-shoutbox'}
    end
end

-- VORUEBERGEHEND (14.09.2026): ethtool auf den Geraeten mit Realtek RTL8221B
-- am 2,5G-Port (TR3000 laut DTS; WR3000H v1 und M3000 laut OpenWrt-Forum,
-- neuere Revisionen teils mit Motorcomm YT8821). Nicht noetig bei GL-MT3000,
-- NWA50AX Pro, MR90X, TUF-AX4200: dort MaxLinear GPY211C. Zur Diagnose des Link-Problems
-- (openwrt/openwrt#17505; freifunk-docs rtl8221b-2g5-wan-2023.2.md): Link-Zustand
-- ansehen (ethtool eth0) und Aushandlung ohne Neustart neu anstossen
-- (ethtool -r eth0). Wieder raus, sobald geklaert ist, ob ein Port-Reset statt
-- eines Neustarts hilft.
if device({
    'cudy-tr3000-v1',
    'cudy-tr3000-256mb-v1',
    'cudy-wr3000h-v1',
    'cudy-wr3000p-v1',
    'cudy-m3000-v1',
}) then
    packages {'ethtool'}                 -- openwrt
end

-- Aruba AP-324/AP-325: Wird beim Einschalten der Reset-Taster gehalten, loescht
-- der Bootloader (APBoot) beide Images und seine Umgebung, das Geraet startet
-- dann nicht mehr. Das Paket setzt dort einmalig disable_reset_button=yes
-- (25.12.2026, mangels Geraet nicht selbst getestet).
if device({
    'aruba-ap-32x',
}) then
    packages {'ffac-ap325-no-reset-wipe'} -- community
end

if target('x86', '64') then
    -- Guest Agent fuer QEMU und VMware
    packages {
        'qemu-ga',
        'open-vm-tools',                 -- openwrt-packages
    	'kmod-vmxnet3',
    }
end

if target('x86') and not target('x86', 'legacy') then
    packages(pkgs_pci)
    packages(pkgs_hid)
end

if target('bcm27xx') then
    packages(pkgs_hid)
end

-- mt7915: Unter 2023.2 kamen hier ffac-mt7915-maxinactivity und
-- neanderfunk-mt7915-backlog hinzu (Backlog, openwrt/mt76#1009), beide gibt es
-- nicht mehr. Die Power-Save/AQL-Patches (#3673), unter 2025.1 aus
-- gluon-patches-hardware kernel/mt7915-ps-aql, bringt Gluon 2026.1 selbst mit.
-- neanderfunk-hotfix wifi_firmware bleibt. Vorgeschichte (Stand OpenWrt 23.05)
-- in docs/mt7915-analyse.md, Neubewertung im Feed
-- docs/gluon-2025.1-kompatibilitaet.md (50b249a).

-- Images ja, Manifest nein (adorfer 27.09.2026): Geraete, deren Compat-Level
-- mit OpenWrt 24.10 einen Major-Sprung macht. sysupgrade lehnt das ab (nur
-- Minor-Spruenge uebergeht der Autoupdater mit --ignore-minor-compat-version).
-- Stuende das Image im Manifest, laede ein Knoten auf 2023.2 es stuendlich
-- und lehnte das sysupgrade jedes Mal ab. Ohne Eintrag findet der
-- Autoupdater nichts; die Knoten bleiben auf 2023.2.6, die Images liegen fuer
-- den Handbetrieb bereit. disable_manifest() kommt aus gluon-patches-fixes
-- (build/disable-manifest).
--
-- EdgeRouter X/X-SFP (1.1 -> 2.0) stehen hier nicht mehr: gluon-patches-hardware
-- devices/erx-ka-imagename (eb136fa) benennt sie in ubiquiti-edgerouter-x-ka bzw.
-- -x-sfp-ka um. Nicht migrierte ERX finden damit keine Manifestzeile, migrierte
-- (melden -ka) bekommen normale Updates. Die ERX-Migration ist seit 06.11.2026
-- abgeschlossen, kein bekannter ERX steht mehr auf 2023.2.
-- Xiaomi Redmi AX6S/AX3200 (1.0 -> 2.0, neues Flash-Layout, Neuinstallation
-- ueber factory.bin) steht seit 22.12.2026 wieder im Manifest: Wer
-- ihn jetzt in Betrieb nimmt, hat das neue Layout. Ein Knoten, der noch auf
-- 2023.2 steht, laedt das Image stuendlich, sysupgrade lehnt es ab; er laeuft
-- weiter wie bisher.
-- Linksys E8450 UBI (1.0 -> 2.0).
-- Grundlage: Vergleich DEVICE_COMPAT_VERSION aller Geraete zwischen dem
-- OpenWrt von Gluon v2023.2.6 und v2025.1.x 0ad3ad5 (27.09.2026); bis Gluon ac283dfb
-- (OpenWrt 34fa4b1af5) keine Aenderung an DEVICE_COMPAT_VERSION (26.11.2026).
if device({
    'linksys-e8450-ubi',
}) then
    disable_manifest()
end
