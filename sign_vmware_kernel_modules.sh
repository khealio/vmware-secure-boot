#!/bin/bash

if [[ "$USER" == "root" ]]; then
    # Exit immediately on errors
    set -e

    SIGNING_ERROR_RETRY="Unable to sign vmmon kernel module -- Attempting to generate modules"
    SIGNING_ERROR_FATAL="ERROR: Error signing kernel module. The module may not exist or something else went wrong. Please try running VMWare and following the prompts on screen and checking your installation for errors."

    # Create a directory to store the keys in temporarily
    DIR="vmware_keys"
    mkdir $DIR

    # Run on script exit under any conditions
    trap 'rm -rf $DIR' EXIT

    echo "Generating new secure boot keys -- they expire in 1000 years"
    if ! openssl req -new -x509 -newkey rsa:2048 -keyout $DIR/MOK.priv -outform DER -out $DIR/MOK.der -nodes -days 36500 -subj "/CN=VMware/" ; then
        echo "ERROR: Unable to generate secure boot keys."
        exit 1
    fi

    echo "Signing vmmon kernel module"

    # Sign vmmon kernel module, if it doesn't work then run VMWare binary for generating these modules -- they may not exist
    if ! /usr/src/kernels/"$(uname -r)"/scripts/sign-file sha256 $DIR/MOK.priv $DIR/MOK.der "$(modinfo -n vmmon)" ; then
        echo $SIGNING_ERROR_RETRY

        # VMWare normally runs this command
        modconf=$(vmware-modconfig --console --install-all)

        echo "vmware-modconfig returned ${modconf}"

        echo "Signing vmmon kernel module"

        # If we fail here, the above also probably failed
        echo
        if ! /usr/src/kernels/"$(uname -r)"/scripts/sign-file sha256 $DIR/MOK.priv $DIR/MOK.der "$(modinfo -n vmmon)" ; then
            echo $SIGNING_ERROR_FATAL
            exit 2;
        fi
    fi

    # Same error checking not performed here -- assumed that if this fails it's for a different reason
    echo "Signing vmnet kernel module"
    if ! /usr/src/kernels/"$(uname -r)"/scripts/sign-file sha256 $DIR/MOK.priv $DIR/MOK.der "$(modinfo -n vmnet)" ; then
        echo $SIGNING_ERROR_FATAL
        exit 2;
    fi

    echo "Importing secure boot keys"
    if ! mokutil --import $DIR/MOK.der ; then
        echo "ERROR: Unable to import secure boot keys."
        exit 3;
    fi

    echo "All done - please reboot and import the new secure boot keys"
else
    echo "ERROR: Script must be run as root"
    exit -1;
fi

