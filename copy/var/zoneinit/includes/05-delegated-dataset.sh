#!/bin/bash

if DDS=$(/opt/core/bin/dds); then
	zfs create ${DDS}/opencloud || true
	zfs set mountpoint=/var/db/opencloud ${DDS}/opencloud

	# znapzend for backup
	znapzendzetup create --recursive --tsformat='%Y-%m-%d-%H%M%S' --donotask \
		SRC '7day=>8hour,30day=>1day,1year=>1week,10year=>1month' ${DDS}
	/usr/sbin/svcadm enable svc:/pkgsrc/znapzend:default
else
	mkdir /var/db/opencloud
fi

# update permissions for git usage
chown opencloud:opencloud \
	/var/db/opencloud
