#!/bin/bash

if [[ "$USER" == "root" ]]; then
    # Exit immediately on errors
    set -e

    # Create a directory to store the keys in temporarily
    DIR="vmware_keys"
    mkdir $DIR

    # Run on script exit under any conditions
    trap 'rm -rf $DIR' EXIT

    echo "Generating new secure boot keys -- they expire in 1000 years"
    openssl req -new -x509 -newkey rsa:2048 -keyout $DIR/MOK.priv -outform DER -out $DIR/MOK.der -nodes -days 36500 -subj "/CN=VMware/"

    echo "Signing vmmon kernel module"

    # Sign vmmon kernel module, if it doesn't work then run VMWare binary for generating these modules -- they may not exist
    if ! /usr/src/kernels/"$(uname -r)"/scripts/sign-file sha256 $DIR/MOK.priv $DIR/MOK.der "$(modinfo -n vmmon)" ; then
        echo "modinfo failed -- Attempting to generate VMWare kernel modules"

        # VMWare normally runs this command
        # If that fails, just exit; user has bigger problems
        if ! /usr/bin/vmware-modconfig --console --install-all ; then
            echo "ERROR: Failed to generate VMWare kernel modules. Please try running VMWare and/or check your installation for errors."
            exit 1;
        fi
    fi

    # Same error checking not performed here -- assumed that if this fails it's for a different reason
    echo "Signing vmnet kernel module"
    /usr/src/kernels/"$(uname -r)"/scripts/sign-file sha256 $DIR/MOK.priv $DIR/MOK.der "$(modinfo -n vmnet)"

    echo "Importing secure boot keys"
    mokutil --import $DIR/MOK.der

    echo "All done - please reboot and import the new secure boot keys"
else
    echo "ERROR: Script must be run as root"
fi

