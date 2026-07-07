$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\komplain_screen.dart'
(Get-Content $file) -replace 'List<File> _imageFiles = \[\];', 'final List<File> _imageFiles = [];' -replace 'value: _selectedAlasan', 'initialValue: _selectedAlasan' -replace '\.\.\._imageFiles\.map\(\(f\) => f\.path\)\.toList\(\)', '..._imageFiles.map((f) => f.path)' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\buyer\review_screen.dart'
(Get-Content $file) -replace 'List<File> _selectedImages = \[\];', 'final List<File> _selectedImages = [];' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\jastiper\jastiper_add_product_screen.dart'
(Get-Content $file) -replace 'List<File> _imageFiles = \[\];', 'final List<File> _imageFiles = [];' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\jastiper\jastiper_edit_product_screen.dart'
(Get-Content $file) -replace 'List<File> _newImageFiles = \[\];', 'final List<File> _newImageFiles = [];' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\profile\address_screen.dart'
(Get-Content $file) -replace 'List _savedAddresses = \[\];', 'final List _savedAddresses = [];' -replace 'List<dynamic> _savedAddresses = \[\];', 'final List<dynamic> _savedAddresses = [];' | Set-Content $file

$file = 'D:\laragon\www\jastgo_app\lib\screens\profile\edit_profile_screen.dart'
(Get-Content $file) -replace 'value: _selectedGender,', 'initialValue: _selectedGender,' | Set-Content $file
