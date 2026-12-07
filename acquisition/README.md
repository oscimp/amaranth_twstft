C++ data acquisition from two BasicRX fitted in an X310 connected by a 10 Gb
Ethernet interface. The associated crontab and data acquisition script (assumes
``/usr/bin/nice`` is suid root) provided as well to automate acquisition.

<img src="setup.png">

Broadcasting the signal is controlled by the ``getinterrupt.py`` manually launched
on the PC controlling the SDR and probing the NTP state to decide when to send a command
to the FPGA to start broadcasting.

Recording the X310 stream is performed through a 10 GbEthernet link to a PC storing on 
SSD: make sure to regularly
``sudo fstrim -v /data`` where ``/data/`` is the SSD mouting point and mount with
``lazytime,norelatime,noatime`` to reduce file access load. The data storage medium
is formatted as EXT2 filesystem to avoid journaling.

When updating to a new environment, make sure to
* update the working directory ``rep`` in ``goprocess.sh`` and ``gosampling.sh``
* update the working directory (``datalocation='./'``) and code directory
(``codelocation='...'``) in all the Octave files
* update the speaker (``OP=0`` for LTFB or SP or ``OP=1`` for OP)
* update the reference and surveillance channels (``channel=1`` or ``channel=2``)
* update the working directory at the end of the Octave script when moving the processed files
* update the broadcast code in ``getinterrupt.py``
* update the number of stations participating in the link to determine when to move the
binary file to the ``done`` subdirectory

When changing scheduled times, make sure the ``get_interrupt.py`` Python
script polling the 1-PPS to determine when to start broadcasting with respect 
to NTP time is consistent with the ``crontab`` data acquisition settings.

