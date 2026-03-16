#!/system/bin/sh
#
#如发现模块BUG，执行此脚本文件，把结果截图给作者，谢谢！
#
MODDIR=${0%/*}
if [ -x "$MODDIR/curl" ] || type curl > /dev/null 2>&1; then
	# Environment snapshot for debugging.
	echo "serialno.$(getprop ro.serialno | sed -n 's/ //g;$p'),release.$(getprop ro.build.version.release | sed -n 's/ //g;$p'),sdk.$(getprop ro.build.version.sdk | sed -n 's/ //g;$p'),brand.$(getprop ro.product.brand | sed -n 's/ //g;$p'),model.$(getprop ro.product.model | sed -n 's/ //g;$p')"

	if [ -x "$MODDIR/curl" ]; then
		echo "curl=module"
	else
		echo "curl=system"
	fi

	md5_impl=""
	if command -v md5sum > /dev/null 2>&1; then
		md5_impl="md5sum"
	elif command -v toybox > /dev/null 2>&1 && toybox md5sum /dev/null > /dev/null 2>&1; then
		md5_impl="toybox md5sum"
	elif command -v busybox > /dev/null 2>&1 && busybox md5sum /dev/null > /dev/null 2>&1; then
		md5_impl="busybox md5sum"
	else
		md5_impl="(none)"
	fi
	echo "md5=$md5_impl"

	config_conf=""
	if [ -f "$MODDIR/config.conf" ]; then
		config_conf="$(egrep -v '^#' "$MODDIR/config.conf")"
		app_list="$(echo "$config_conf" | egrep '^app=' | sed -n 's/app=//g;s/ //g;$p')"
		echo "app_list=$app_list"
	fi

	MF_notification="$(dumpsys notification --noredact | sed -n 's/\\//g;p')"
	if [ ! -n "$MF_notification" ]; then
		MF_notification="$(dumpsys notification | sed -n 's/\\//g;p')"
		if [ ! -n "$MF_notification" ]; then
			echo "无法获取消息通知列表"
			exit 0
		fi
	fi
	MF_NotificationRecord="$(echo -e $MF_notification | sed -n 's/NotificationRecord(/\\nNotificationRecord(/g;p')"
	MF_Message="$(echo -e "$MF_NotificationRecord" | sed -n 's/mAdjustments=\[.*//g;s/stats=SingleNotificationStats{.*//g;p')"

	if [ -n "$app_list" ]; then
		Message_list="$(echo "$MF_Message" | egrep 'NotificationRecord\(' | egrep "$app_list")"
	else
		Message_list="$(echo "$MF_Message" | egrep 'NotificationRecord\(')"
	fi

	echo ""
	echo "---- dedup preview ----"
	Message_n="$(echo "$Message_list" | wc -l)"
	until [ "$Message_n" = "0" ] ; do
		Message_p="$(echo "$Message_list" | sed -n "${Message_n}p")"
		MF_pkg="$(echo "$Message_p" | sed -n 's/.* pkg=//g;s/ .*//g;$p')"
		Message_key="$(echo "$Message_p" | sed -n 's/.* key=//g;s/ .*//g;$p')"

		ticker_Text="$(echo "$Message_p" | egrep 'tickerText=' | sed -n 's/.*tickerText=//g;s/ contentView=.*//g;s/\"/\\\"/g;$p')"
		android_title="$(echo "$Message_p" | egrep 'android\.title=' | sed -n 's/.*android\.title=//g;s/) android\..*//g;s/) isVideoCall=.*//g;s/.*String (//g;s/\"/\\\"/g;$p')"
		android_text="$(echo "$Message_p" | egrep 'android\.text=' | sed -n 's/.*android\.text=//g;s/) android\..*//g;s/.*String (//g;s/\"/\\\"/g;$p')"

		content_for_id="$android_title: $android_text"
		content_for_id="$(echo "$content_for_id" | tr '\r\n' ' ' | sed -n 's/[[:space:]]\+/ /g;s/^ //g;s/ $//g;p' | cut -c1-200)"
		if [ -z "$content_for_id" ]; then
			content_for_id="no_text"
		fi
		dedup_src="${MF_pkg}__${content_for_id}"
		Message_id=""
		if command -v md5sum > /dev/null 2>&1; then
			Message_id="$(printf '%s' "$dedup_src" | md5sum | cut -d' ' -f1)"
		elif command -v toybox > /dev/null 2>&1 && toybox md5sum /dev/null > /dev/null 2>&1; then
			Message_id="$(printf '%s' "$dedup_src" | toybox md5sum | cut -d' ' -f1)"
		elif command -v busybox > /dev/null 2>&1 && busybox md5sum /dev/null > /dev/null 2>&1; then
			Message_id="$(printf '%s' "$dedup_src" | busybox md5sum | cut -d' ' -f1)"
		else
			Message_id="$dedup_src"
		fi

		echo "pkg=$MF_pkg key=$Message_key"
		echo "title=$android_title"
		echo "text=$android_text"
		echo "ticker=$ticker_Text"
		echo "content_for_id=$content_for_id"
		echo "dedup_src=$dedup_src"
		echo "dedup_id=$Message_id"
		echo ""

		Message_n="$(( Message_n - 1 ))"
	done

	echo "---- raw notifications ----"
	echo "$MF_Message"
else
	echo "系统缺少curl命令模块：无法转发消息，请安装curl模块后再使用"
fi
