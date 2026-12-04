# junipermanager
Bash utility app to manage Juniper EX3300 family of switches. Specifically I use this to make some switch ports "dumb" so that it doesn't stop Spanning Tree Protocol STP packets. My Nest mesh access points use STP and can't handle being hardwired if that is blocked. The script makes it simple to apply or remove all of those changes to ports on the switch. My Nest wifi access points now work fine so long as I set them up in the right sequence:
1) Factory reset. Hold down the bottom button until solid yellow then let go. Once it flashes blue it is ready to configure.
3) Don't connect ethernet. Join the AP wirelessly with the Google Home app to the network, while right next to the base router point
4) Once connected let it settle out for a few minutes, then unplug it
5) Use JuniperManager to Flush MAC & ARP Caches
6) Use JuniperManager to Toggle On "Dumb Mode" on the physical port the AP will hang off of
7) The AP does not have to be directly connected, it can reside on a secondary switch that hangs off the "dumb" port
8) Plug the ethernet cable into the upstream port labeled with a globe.
5) Plug power into the AP. It should see the wired connection as it boots up.
6) Check the AP settings in Google Home. It should show "wired"
7) What's not to like about animated ASCII art?
<img width="504" height="504" alt="juniperManager" src="https://github.com/user-attachments/assets/a6abb7e7-6527-4bd7-ad4a-c09b7f4586ec" />
