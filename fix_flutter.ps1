$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\checkout_screen.dart'
(Get-Content $file) -replace ' = null;', ';' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\home_screen.dart'
(Get-Content $file) | Where-Object { $_ -notmatch 'Color _accentTeal =' -and $_ -notmatch 'bool _isLoggedIn =' } | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\komplain_screen.dart'
(Get-Content $file) -replace 'List<XFile> _imageFiles = \[\];', 'final List<XFile> _imageFiles = [];' -replace 'value:', 'initialValue:' -replace '\.toList\(\)', '' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\midtrans_payment_screen.dart'
(Get-Content $file) -replace '\.withOpacity\((.*?)\)', '.withValues(alpha: $1)' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\request_barang\my_requests_screen.dart'
(Get-Content $file) -replace '\.toList\(\)', '' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\review_screen.dart'
(Get-Content $file) -replace 'List<XFile> _selectedImages = \[\];', 'final List<XFile> _selectedImages = [];' -replace '\.toList\(\)', '' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\chat\chat_detail_screen.dart'
(Get-Content $file) -replace '\$\{([a-zA-Z0-9_]+)\}', '$' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\jastiper\jastiper_add_product_screen.dart'
(Get-Content $file) -replace 'List<XFile> _imageFiles = \[\];', 'final List<XFile> _imageFiles = [];' -replace '\.withOpacity\((.*?)\)', '.withValues(alpha: $1)' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\jastiper\jastiper_edit_product_screen.dart'
(Get-Content $file) -replace 'List<XFile> _newImageFiles = \[\];', 'final List<XFile> _newImageFiles = [];' -replace '\.withOpacity\((.*?)\)', '.withValues(alpha: $1)' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\profile\address_screen.dart'
(Get-Content $file) -replace 'List<dynamic> _savedAddresses = \[\];', 'final List<dynamic> _savedAddresses = [];' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\profile\edit_profile_screen.dart'
(Get-Content $file) -replace 'value:', 'initialValue:' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\profile\rekening_screen.dart'
$content = Get-Content $file -Raw
$content = $content -replace 'if \((.*?)\) return;', 'if ($1) { return; }'
Set-Content $file -Value $content -NoNewline

$file = 'D:\laragon\www\jastgo_app\lib\screens\jastiper\jastiper_saldo_screen.dart'
$content = Get-Content $file -Raw
$content = $content -replace 'if \((.*?)\) return;', 'if ($1) { return; }'
Set-Content $file -Value $content -NoNewline
