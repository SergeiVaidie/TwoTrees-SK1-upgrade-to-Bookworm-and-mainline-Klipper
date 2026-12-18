# Host status

On the SK1 Linux host, run `sh scripts/check-sk1.sh` from the project directory. The script reads unit state, interface address presence and controller device nodes. It makes no changes and needs no sudo. It deliberately omits credentials, addresses and board IDs.

NetworkManager is normally inactive on the reference build. An unplugged Ethernet port can have no address. A UART device node alone cannot prove that the toolhead responds. Check Klipper’s live status as well.
