-- ERZEUGT von scripts/usb-geraete.py, nicht von Hand aendern.
-- Stand: gluon=bdba980ae21a openwrt=28b2ec11ef18 hardware=eab368fe6601
-- Gluon-Geraete mit USB-Port: OpenWrt-Profil bringt einen USB-Host-Treiber
-- mit UND der Device-Tree schaltet einen USB-Knoten ein.
-- Eingebunden von image-customization.lua per include(); gibt zwei
-- Werte zurueck: usb_port (Liste 1) und usb_wenig_flash (Liste 2, die
-- Geraete aus Liste 1 mit IMAGE_SIZE unter 10240k).
-- ohne Device-Tree im OpenWrt-Baum, nur nach Paketen: mediatek-filogic: bananapi-bpi-r3
local usb_port = device({
    -- ath79-generic
    'alfa-network-ap121f',
    'buffalo-wzr-hp-ag300h',
    'buffalo-wzr-600dhp',
    'buffalo-wzr-hp-g300nh-rtl8366s',
    'buffalo-wzr-hp-g450h-wzr-450hp',
    'devolo-wifi-pro-1750e',
    'd-link-dir-505',
    'd-link-dir825b1',
    'gl.inet-6416',
    'gl.inet-gl-ar150',
    'gl.inet-gl-ar300m-lite',
    'gl.inet-gl-ar300m16',
    'gl.inet-gl-ar750',
    'librerouter-v1',
    'netgear-wndr3700',
    'netgear-wndr3700-v2',
    'netgear-wndr3800',
    'netgear-wndr3800ch',
    'netgear-wnr2200-8m',
    'netgear-wnr2200-16m',
    'netgear-wndrmac-v2',
    'onion-omega',
    'openmesh-a40',
    'openmesh-a60',
    'sophos-ap100',
    'sophos-ap55',
    'teltonika-rut230-v1',
    'tp-link-archer-a7-v5',
    'tp-link-archer-c5-v1',
    'tp-link-archer-c7-v2',
    'tp-link-archer-c7-v4',
    'tp-link-archer-c7-v5',
    'tp-link-archer-c59-v1',
    'tp-link-archer-d50-v1',
    'tp-link-tl-wdr3500-v1',
    'tp-link-tl-wdr3600-v1',
    'tp-link-tl-wdr4300-v1',
    'tp-link-tl-wr810n-v1',
    'tp-link-tl-wr842n-v3',
    'tp-link-tl-wr902ac-v1',
    'tp-link-tl-wr1043nd-v2',
    'tp-link-tl-wr1043nd-v3',
    'tp-link-tl-wr1043nd-v4',
    'tp-link-tl-wr2543n-nd',
    'ubiquiti-rocket-m-xm',
    'ubiquiti-unifi-ac-pro',
    'zyxel-nbg6616',
    -- ath79-mikrotik
    'mikrotik-routerboard-wapr-2nd',
    -- ath79-nand
    'aerohive-hiveap-121',
    'gl.inet-gl-ar300m-nor',
    'gl.inet-gl-ar750s-nor',
    'gl.inet-gl-e750',
    'gl.inet-gl-xe300',
    'netgear-wndr3700-v4',
    'netgear-wndr4300',
    'zte-mf281',
    'zte-mf286r',
    'zyxel-nbg6716',
    -- ipq40xx-chromium
    'google-wifi-gale',
    -- ipq40xx-generic
    'aruba-ap-303h',
    'asus-lyra-map-ac2200',
    'asus-lyra-mini-map-ac1300',
    'avm-fritz-box-4040',
    'avm-fritz-box-7530',
    'gl.inet-gl-ap1300',
    'gl.inet-gl-b1300',
    'linksys-ea6350v3',
    'linksys-ea8300-dallas',
    'linksys-mr8300-dallas',
    'linksys-whw01',
    'linksys-whw03-v2-velop',
    'netgear-rbr50',
    'netgear-rbs50',
    'openmesh-a42',
    'openmesh-a62',
    'plasma-cloud-pa1200',
    'zte-mf289f',
    'zyxel-nbg6617',
    '8devices-jalapeno',
    -- ipq40xx-mikrotik
    'mikrotik-hap-ac2',
    -- ipq806x-generic
    'aruba-ap-32x',
    'tp-link-archer-c2600',
    'netgear-nighthawk-x4s-r7800',
    'ubiquiti-unifi-ac-hd',
    -- lantiq-xrx200
    'avm-fritz-box-3370-rev-2-hynix-nand',
    'avm-fritz-box-3370-rev-2-micron-nand',
    'avm-fritz-box-3390',
    'avm-fritz-box-7360-sl',
    'avm-fritz-box-7360-v2',
    'avm-fritz-box-7362-sl',
    'avm-fritz-box-7430',
    'arcadyan-vgv7510kw22',
    -- lantiq-xrx200_legacy
    'tp-link-td-w8970',
    'tp-link-td-w8980',
    -- lantiq-xway
    'netgear-dgn3500b',
    -- mediatek-filogic
    'asus-rt-ax59u',
    'asus-tuf-ax4200',
    'asus-tuf-ax6000',
    'cudy-tr3000-256mb-v1',
    'cudy-tr3000-v1',
    'cudy-wr3000p-v1',
    'cudy-wr3000u-v1',
    'gl.inet-gl-mt2500',
    'gl.inet-gl-mt3000',
    'gl.inet-gl-mt6000',
    'openwrt-one',
    'tp-link-fr365-v1',
    'acer-predator-connect-w6',
    'acer-predator-connect-w6d',
    'asus-tuf-ax4200q',
    'bananapi-bpi-r3',
    'bananapi-bpi-r3-mini',
    'iptime-ax7800m-6e',
    'tp-link-archer-ax80-v1',
    'tp-link-tl-xdr4288',
    'tp-link-tl-xdr6086',
    'tp-link-tl-xdr6088',
    'tp-link-tl-xtr8488',
    'wavlink-wl-wn536ax6-a',
    'zyxel-ex5601-t0',
    'zyxel-ex5601-t0-openwrt-u-boot-layout',
    'zyxel-ex5700-telenor',
    -- mediatek-mt7622
    'linksys-e8450-ubi',
    -- mpc85xx-p1010
    'sophos-red-15w-rev.1',
    'tp-link-tl-wdr4900-v1',
    -- mpc85xx-p1020
    'aerohive-hiveap-330',
    'extreme-networks-ws-ap3825i',
    'ocedo-panda',
    -- qualcommax-ipq60xx
    'gl.inet-gl-ax1800',
    'gl.inet-gl-axt1800',
    -- qualcommax-ipq807x
    'linksys-mx4200v1',
    'linksys-mx5300',
    -- ramips-mt7620
    'asus-rt-ac51u',
    'gl-mt300a',
    'gl-mt300n',
    'gl-mt750',
    'nexx-wt3020-8m',
    'tp-link-archer-c2-v1',
    'tp-link-archer-c20-v1',
    'tp-link-archer-c20i',
    'tp-link-archer-c50-v1',
    'xiaomi-miwifi-mini',
    -- ramips-mt7621
    'asus-rt-ac57u-v1',
    'asus-rt-ax53u',
    'cudy-wr1300-v1',
    'd-link-dir-860l-b1',
    'd-link-dir-882-a1',
    'genexis-pulse-ex400',
    'gl.inet-gl-mg1300',
    'gl.inet-gl-mt1300',
    'netgear-r6220',
    'netgear-r6260',
    'netgear-wac104',
    'netgear-wndr3700-v5',
    'plasma-cloud-pax1800-lite',
    'wavlink-ws-wn572hp3-4g',
    'xiaomi-mi-router-3g',
    'zbtlink-zbt-wg3526-16m',
    'zbtlink-zbt-wg3526-32m',
    'mikrotik-routerboard-750gr3',
    -- ramips-mt76x8
    'cudy-tr1200-v1',
    'gl-mt300n-v2',
    'netgear-r6120',
    'ravpower-rp-wd009',
    'tp-link-tl-mr3020-v3',
    'tp-link-tl-mr3420-v5',
    'tp-link-tl-mr6400-v5',
    'tp-link-tl-wr902ac-v3',
    'tp-link-tl-wr902ac-v4',
    'vocore2',
})

-- davon mit weniger als 10240k Firmware-Platz (IMAGE_SIZE)
local usb_wenig_flash = device({
    -- ath79-generic
    'd-link-dir-505',  -- 7680k
    'd-link-dir825b1',  -- 7808k
    'librerouter-v1',  -- 7936k
    'netgear-wndr3700',  -- 7680k
    'netgear-wnr2200-8m',  -- 7808k
    'openmesh-a40',  -- 7808k
    'openmesh-a60',  -- 7808k
    'tp-link-archer-d50-v1',  -- 7808k
    'tp-link-tl-wdr3500-v1',  -- 8000k
    'tp-link-tl-wdr3600-v1',  -- 8000k
    'tp-link-tl-wdr4300-v1',  -- 8000k
    'tp-link-tl-wr810n-v1',  -- 8000k
    'tp-link-tl-wr902ac-v1',  -- 7360k
    'tp-link-tl-wr1043nd-v2',  -- 8000k
    'tp-link-tl-wr1043nd-v3',  -- 8000k
    'tp-link-tl-wr2543n-nd',  -- 8000k
    'ubiquiti-rocket-m-xm',  -- 7448k
    -- lantiq-xrx200_legacy
    'tp-link-td-w8970',  -- 7680k
    'tp-link-td-w8980',  -- 7680k
    -- ramips-mt7620
    'nexx-wt3020-8m',  -- 7872k
    'tp-link-archer-c2-v1',  -- 7808k
    'tp-link-archer-c20-v1',  -- 7808k
    'tp-link-archer-c20i',  -- 7808k
    'tp-link-archer-c50-v1',  -- 7808k
    -- ramips-mt76x8
    'tp-link-tl-mr3020-v3',  -- 7808k
    'tp-link-tl-mr3420-v5',  -- 7808k
    'tp-link-tl-mr6400-v5',  -- 7808k
    'tp-link-tl-wr902ac-v3',  -- 7808k
    'tp-link-tl-wr902ac-v4',  -- 7808k
})

return usb_port, usb_wenig_flash
