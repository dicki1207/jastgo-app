$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\home_screen.dart'
(Get-Content $file) -replace 'setState\(\(\) \{', "bool _isLoggedIn = false;
    setState(() {" | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\komplain_screen.dart'
(Get-Content $file) -replace 'initialValue:', 'value:' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\profile\edit_profile_screen.dart'
(Get-Content $file) -replace 'initialValue:', 'value:' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\chat\chat_detail_screen.dart'
(Get-Content $file) -replace '$([a-zA-Z0-9_]+)\[', '${$1[' | Set-Content $file
