# junipermanager
Juniper Switch Manager to make Nest Wifi mesh networking work over wired backhaul. There are some other useful capabilities as well. This Bash utility app connects to the switch and provides a menu for performing functions, without having to remember the JuneOS commands. This was built for the Juniper EX3300 family of switches, although other JuneOS switches may work. Specifically I use this to make some switch ports "dumb" so that those ports don't block Spanning Tree Protocol STP packets. Nest mesh access points use STP and can't handle being hardwired if STP is blocked (the switch wants to be in charge of STP). The script makes it simple to apply or remove all of those changes to ports on the switch. My Nest wifi access points now work fine so long as I set them up in the right sequence:
1) Factory reset. Hold down the bottom button until solid yellow then let go. Once it flashes blue it is ready to configure.
3) Don't connect ethernet. Join the AP wirelessly with the Google Home app to the network, while right next to the base router point
4) Once connected let it settle out for a few minutes, then unplug it
5) `chmod +x ./JuniperManager.sh`
6) `./JuniperManager.sh`
7) First "Show Dumb Port & Protocol Config" to see RSTP & LLDP overrides
8) Use JuniperManager to Toggle On "Dumb Mode" on the physical port the AP will hang off
9) View the dumb configuration again, you should see your ports
10) Use JuniperManager to Flush MAC & ARP Caches
11) The AP does not have to be directly connected, it can reside on a secondary switch that hangs off the "dumb" port
12) Plug the ethernet cable into the upstream port on the Nest that is labeled with a globe icon.
5) Plug power into the AP. It should see the wired connection as it boots up.
6) Check the AP settings in Google Home. It should show "wired"
7) Huzzah!
8) What's not to like about animated ASCII art?
Tested on Pop!_OS 22.04 (Linux)
<img width="496" height="755" alt="Screenshot from 2026-12-06 11-55-08" src="https://github.com/user-attachments/assets/38b998ae-b03c-403e-97fb-c1b8a7cfdbc4" />

