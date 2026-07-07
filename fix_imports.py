import os
import re

screens_map = {
    "login_screen.dart": "auth",
    "register_screen.dart": "auth",
    "forgot_password_screen.dart": "auth",
    "reset_password_screen.dart": "auth",
    "otp_verification_screen.dart": "auth",
    "onboarding_screen.dart": "auth",
    "splash_screen.dart": "auth",
    
    "jastiper_dashboard.dart": "jastiper",
    "jastiper_add_product_screen.dart": "jastiper",
    "jastiper_edit_product_screen.dart": "jastiper",
    "jastiper_my_products_screen.dart": "jastiper",
    "jastiper_registration_screen.dart": "jastiper",
    "jastiper_register_screen.dart": "jastiper",
    "jastiper_update_status.dart": "jastiper",
    
    "home_screen.dart": "buyer",
    "keranjang_screen.dart": "buyer",
    "checkout_screen.dart": "buyer",
    "checkout_success_screen.dart": "buyer",
    "midtrans_payment_screen.dart": "buyer",
    "payment_screen.dart": "buyer",
    "payment_success_screen.dart": "buyer",
    "payment_instruction_screen.dart": "buyer",
    "upload_bayar_screen.dart": "buyer",
    "tracker_screen.dart": "buyer",
    "product_detail_screen.dart": "buyer",
    "jastiper_storefront_screen.dart": "buyer",
    
    "chat_list_screen.dart": "chat",
    "chat_detail_screen.dart": "chat",
    
    "profile_screen.dart": "profile",
    "edit_profile_screen.dart": "profile",
    "profile_edit_screen.dart": "profile",
    "address_screen.dart": "profile",
    "rekening_screen.dart": "profile",
    
    "main_navigation.dart": "common",
    "transaksi_screen.dart": "common",
    "order_detail_screen.dart": "common",
    "notification_screen.dart": "common",
    "help_center_screen.dart": "common",
    "report_screen.dart": "common",
    "network_error_screen.dart": "common",
}

def resolve_new_import(current_file_path, imported_path):
    parts = imported_path.split('/')
    filename = parts[-1]
    
    current_dir = os.path.dirname(current_file_path)
    current_folder_name = os.path.basename(current_dir)
    
    if filename in screens_map:
        target_subfolder = screens_map[filename]
        
        if current_dir == '':
            return f"screens/{target_subfolder}/{filename}"
        elif current_dir == 'screens':
            return f"{target_subfolder}/{filename}"
        elif current_dir.replace('\\', '/').startswith('screens/'):
            if target_subfolder == current_folder_name:
                return filename
            else:
                return f"../{target_subfolder}/{filename}"
        else:
            depth = len(current_dir.replace('\\', '/').split('/'))
            prefix = "../" * depth
            return f"{prefix}screens/{target_subfolder}/{filename}"
    
    if current_dir.replace('\\', '/').startswith('screens/'):
        if imported_path.startswith('../'):
            return f"../{imported_path}"
        
    return imported_path

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    rel_path = os.path.relpath(filepath, 'lib').replace('\\', '/')
    
    def replacer(match):
        full_match = match.group(0)
        import_path = match.group(1)
        
        if import_path.startswith('package:'):
            return full_match
            
        new_import = resolve_new_import(rel_path, import_path)
        if new_import != import_path:
            return f"import '{new_import}';"
        return full_match
        
    new_content = re.sub(r"import\s+'([^']+)';", replacer, content)
    
    if new_content != content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Updated {rel_path}")

lib_dir = 'lib'
for root, dirs, files in os.walk(lib_dir):
    for file in files:
        if file.endswith('.dart'):
            process_file(os.path.join(root, file))
