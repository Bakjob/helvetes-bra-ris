# Minecraft över LAN: "getsockopt" hos den som ansluter (2026-12-19)

**Symptom:** Jakob öppnade sin Minecraft-värld för LAN. En annan spelare på samma
wifi (Tele2_346694) fick `getsockopt` när hon försökte ansluta.

**Orsak:** `firewalld` körs (enabled), och `wlan0` ligger i zonen `public`, som
bara släpper in `ssh` och `dhcpv6-client`. Minecraft lyssnade på TCP 25565
(`ss -tlnp`), så anslutningen blockerades av brandväggen. Datorns adress var
192.168.0.192.

**Lösning:** öppna firewalld:s färdiga tjänst `minecraft` (25565/tcp+udp):
- Tillfälligt, tills omstart: `sudo firewall-cmd --zone=public --add-service=minecraft`
- Permanent: samma kommando med `--permanent`, sedan `sudo firewall-cmd --reload`.
  Det ändrar bara brandväggsregler och stör inte wifi eller sessionen.

Minecraft väljer ibland en annan port när en värld öppnas för LAN, och den
porten visas i chatten. Då måste den porten öppnas i stället
(`--add-port=<port>/tcp`). Hittar den som ansluter inte världen i listan kan hon
använda "Direktanslutning" med `192.168.0.192:25565`.

**Status:** diagnos klar, Jakob kör kommandot. Inte bekräftat att det löste det.
