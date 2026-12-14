#!/bin/bash

# This script requires a my.cnf file in the backup directory, e.g.:
#
# [mariabackup]
# user=bkpuser
# password=
# databases-exclude="devjcmt devomp devukirt ukirt"

KEEP=20

while [[ ($# > 0) ]]; do
    case "$1" in
        --keep)
            if [ $# -lt 2 ]; then
                echo "$0: Missing --keep option"
                exit 1
            fi
            shift
            KEEP=$1
            ;;
        *)
            echo "$0: Unknown option $1"
            exit 1
            ;;
    esac
    shift
done

set -e

TODAY=`date +'%Y%m%d'`

DIR=/opt/db-backups

mariabackup \
    --defaults-file=${DIR}/my.cnf \
    --backup \
    --target-dir=${DIR}/${TODAY}

export LC_ALL=C

# Purge any backups more than three weeks old
purge=`find /opt/db-backups -daystart -maxdepth 1 -type d -ctime +$KEEP`
if [ "X$purge" != "X" ]; then
   rm -rfv $purge
fi

exit 0
