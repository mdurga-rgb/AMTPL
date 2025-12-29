import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:easy_localization/easy_localization.dart';
import '../config/theme.dart';
class IoniconsPicker extends StatefulWidget {
  final String? selectedIconName;
  final Function(String iconName) onIconSelected;
  const IoniconsPicker({
    super.key,
    this.selectedIconName,
    required this.onIconSelected,
  });
  @override
  State<IoniconsPicker> createState() => _IoniconsPickerState();
}
class _IoniconsPickerState extends State<IoniconsPicker> {
  final TextEditingController _searchController = TextEditingController();
  List<IconItem> _filteredIcons = [];
  final List<IconItem> _allIcons = [];
  @override
  void initState() {
    super.initState();
    _initializeIcons();
    _filteredIcons = _allIcons;
    _searchController.addListener(_filterIcons);
  }
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  void _initializeIcons() {
    final iconNames = [
      'call', 'call_outline',
      'phone_portrait', 'phone_portrait_outline',
      'mail', 'mail_outline',
      'mail_open', 'mail_open_outline',
      'chatbubble', 'chatbubble_outline',
      'send', 'send_outline',
      'paper_plane', 'paper_plane_outline',
      'videocam', 'videocam_outline',
      'location', 'location_outline',
      'pin', 'pin_outline',
      'navigate', 'navigate_outline',
      'map', 'map_outline',
      'business', 'business_outline',
      'briefcase', 'briefcase_outline',
      'cart', 'cart_outline',
      'cash', 'cash_outline',
      'card', 'card_outline',
      'wallet', 'wallet_outline',
      'person', 'person_outline',
      'person_add', 'person_add_outline',
      'person_circle', 'person_circle_outline',
      'help_circle', 'help_circle_outline',
      'information_circle', 'information_circle_outline',
      'chatbubble_ellipses', 'chatbubble_ellipses_outline',
      'headset', 'headset_outline',
      'medical', 'medical_outline',
      'warning', 'warning_outline',
      'alert_circle', 'alert_circle_outline',
      'shield', 'shield_outline',
      'shield_checkmark', 'shield_checkmark_outline',
      'add', 'add_circle', 'add_circle_outline',
      'create', 'create_outline',
      'checkmark', 'checkmark_circle', 'checkmark_circle_outline',
      'close', 'close_circle', 'close_circle_outline',
      'logo_facebook', 'logo_twitter', 'logo_instagram', 'logo_whatsapp',
      'logo_linkedin', 'logo_youtube',
      'home', 'home_outline',
      'settings', 'settings_outline',
      'menu', 'menu_outline',
      'search', 'search_outline',
      'notifications', 'notifications_outline',
      'star', 'star_outline',
      'heart', 'heart_outline',
      'bookmark', 'bookmark_outline',
      'share', 'share_outline',
      'download', 'download_outline',
      'cloud_upload', 'cloud_upload_outline',
      'image', 'image_outline',
      'images', 'images_outline',
      'camera', 'camera_outline',
      'document', 'document_outline',
      'document_text', 'document_text_outline',
      'folder', 'folder_outline',
      'link', 'link_outline',
      'globe', 'globe_outline',
      'time', 'time_outline',
      'calendar', 'calendar_outline',
      'lock_closed', 'lock_closed_outline',
      'lock_open', 'lock_open_outline',
      'eye', 'eye_outline',
      'eye_off', 'eye_off_outline',
      'key', 'key_outline',
      'chevron_forward', 'chevron_back',
      'car', 'airplane',
      'keypad', 'keypad_outline',
    ];
    for (final iconName in iconNames) {
      final iconData = _getIconData(iconName);
      if (iconData != null) {
        _allIcons.add(IconItem(
          name: iconName,
          iconData: iconData,
        ));
      }
    }
    _allIcons.sort((a, b) => a.name.compareTo(b.name));
  }
  IconData? _getIconData(String iconName) {
    final iconMap = <String, IconData>{
      'call': Ionicons.call,
      'call_outline': Ionicons.call_outline,
      'phone_portrait': Ionicons.phone_portrait,
      'phone_portrait_outline': Ionicons.phone_portrait_outline,
      'mail': Ionicons.mail,
      'mail_outline': Ionicons.mail_outline,
      'mail_open': Ionicons.mail_open,
      'mail_open_outline': Ionicons.mail_open_outline,
      'chatbubble': Ionicons.chatbubble,
      'chatbubble_outline': Ionicons.chatbubble_outline,
      'send': Ionicons.send,
      'send_outline': Ionicons.send_outline,
      'paper_plane': Ionicons.paper_plane,
      'paper_plane_outline': Ionicons.paper_plane_outline,
      'videocam': Ionicons.videocam,
      'videocam_outline': Ionicons.videocam_outline,
      'location': Ionicons.location,
      'location_outline': Ionicons.location_outline,
      'pin': Ionicons.pin,
      'pin_outline': Ionicons.pin_outline,
      'navigate': Ionicons.navigate,
      'navigate_outline': Ionicons.navigate_outline,
      'map': Ionicons.map,
      'map_outline': Ionicons.map_outline,
      'business': Ionicons.business,
      'business_outline': Ionicons.business_outline,
      'briefcase': Ionicons.briefcase,
      'briefcase_outline': Ionicons.briefcase_outline,
      'cart': Ionicons.cart,
      'cart_outline': Ionicons.cart_outline,
      'cash': Ionicons.cash,
      'cash_outline': Ionicons.cash_outline,
      'card': Ionicons.card,
      'card_outline': Ionicons.card_outline,
      'wallet': Ionicons.wallet,
      'wallet_outline': Ionicons.wallet_outline,
      'person': Ionicons.person,
      'person_outline': Ionicons.person_outline,
      'person_add': Ionicons.person_add,
      'person_add_outline': Ionicons.person_add_outline,
      'person_circle': Ionicons.person_circle,
      'person_circle_outline': Ionicons.person_circle_outline,
      'help_circle': Ionicons.help_circle,
      'help_circle_outline': Ionicons.help_circle_outline,
      'information_circle': Ionicons.information_circle,
      'information_circle_outline': Ionicons.information_circle_outline,
      'chatbubble_ellipses': Ionicons.chatbubble_ellipses,
      'chatbubble_ellipses_outline': Ionicons.chatbubble_ellipses_outline,
      'headset': Ionicons.headset,
      'headset_outline': Ionicons.headset_outline,
      'medical': Ionicons.medical,
      'medical_outline': Ionicons.medical_outline,
      'warning': Ionicons.warning,
      'warning_outline': Ionicons.warning_outline,
      'alert_circle': Ionicons.alert_circle,
      'alert_circle_outline': Ionicons.alert_circle_outline,
      'shield': Ionicons.shield,
      'shield_outline': Ionicons.shield_outline,
      'shield_checkmark': Ionicons.shield_checkmark,
      'shield_checkmark_outline': Ionicons.shield_checkmark_outline,
      'add': Ionicons.add,
      'add_circle': Ionicons.add_circle,
      'add_circle_outline': Ionicons.add_circle_outline,
      'create': Ionicons.create,
      'create_outline': Ionicons.create_outline,
      'checkmark': Ionicons.checkmark,
      'checkmark_circle': Ionicons.checkmark_circle,
      'checkmark_circle_outline': Ionicons.checkmark_circle_outline,
      'close': Ionicons.close,
      'close_circle': Ionicons.close_circle,
      'close_circle_outline': Ionicons.close_circle_outline,
      'logo_facebook': Ionicons.logo_facebook,
      'logo_twitter': Ionicons.logo_twitter,
      'logo_instagram': Ionicons.logo_instagram,
      'logo_whatsapp': Ionicons.logo_whatsapp,
      'logo_linkedin': Ionicons.logo_linkedin,
      'logo_youtube': Ionicons.logo_youtube,
      'home': Ionicons.home,
      'home_outline': Ionicons.home_outline,
      'settings': Ionicons.settings,
      'settings_outline': Ionicons.settings_outline,
      'menu': Ionicons.menu,
      'menu_outline': Ionicons.menu_outline,
      'search': Ionicons.search,
      'search_outline': Ionicons.search_outline,
      'notifications': Ionicons.notifications,
      'notifications_outline': Ionicons.notifications_outline,
      'star': Ionicons.star,
      'star_outline': Ionicons.star_outline,
      'heart': Ionicons.heart,
      'heart_outline': Ionicons.heart_outline,
      'bookmark': Ionicons.bookmark,
      'bookmark_outline': Ionicons.bookmark_outline,
      'share': Ionicons.share,
      'share_outline': Ionicons.share_outline,
      'download': Ionicons.download,
      'download_outline': Ionicons.download_outline,
      'cloud_upload': Ionicons.cloud_upload,
      'cloud_upload_outline': Ionicons.cloud_upload_outline,
      'image': Ionicons.image,
      'image_outline': Ionicons.image_outline,
      'images': Ionicons.images,
      'images_outline': Ionicons.images_outline,
      'camera': Ionicons.camera,
      'camera_outline': Ionicons.camera_outline,
      'document': Ionicons.document,
      'document_outline': Ionicons.document_outline,
      'document_text': Ionicons.document_text,
      'document_text_outline': Ionicons.document_text_outline,
      'folder': Ionicons.folder,
      'folder_outline': Ionicons.folder_outline,
      'link': Ionicons.link,
      'link_outline': Ionicons.link_outline,
      'globe': Ionicons.globe,
      'globe_outline': Ionicons.globe_outline,
      'time': Ionicons.time,
      'time_outline': Ionicons.time_outline,
      'calendar': Ionicons.calendar,
      'calendar_outline': Ionicons.calendar_outline,
      'lock_closed': Ionicons.lock_closed,
      'lock_closed_outline': Ionicons.lock_closed_outline,
      'lock_open': Ionicons.lock_open,
      'lock_open_outline': Ionicons.lock_open_outline,
      'eye': Ionicons.eye,
      'eye_outline': Ionicons.eye_outline,
      'eye_off': Ionicons.eye_off,
      'eye_off_outline': Ionicons.eye_off_outline,
      'key': Ionicons.key,
      'key_outline': Ionicons.key_outline,
      'chevron_forward': Ionicons.chevron_forward,
      'chevron_back': Ionicons.chevron_back,
      'car': Ionicons.car,
      'airplane': Ionicons.airplane,
      'keypad': Ionicons.keypad,
      'keypad_outline': Ionicons.keypad_outline,
    };
    return iconMap[iconName];
  }
  void _filterIcons() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredIcons = _allIcons;
      } else {
        _filteredIcons = _allIcons
            .where((icon) => icon.name.toLowerCase().contains(query))
            .toList();
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select Icon'.tr(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search icons...'.tr(),
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _filteredIcons.isEmpty
                  ? Center(
                      child: Text(
                        'No icons found'.tr(),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      itemCount: _filteredIcons.length,
                      itemBuilder: (context, index) {
                        final iconItem = _filteredIcons[index];
                        final isSelected = widget.selectedIconName == iconItem.name;
                        return InkWell(
                          onTap: () {
                            widget.onIconSelected(iconItem.name);
                            Navigator.of(context).pop();
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              color: isSelected
                                  ? AppColors.primary.withOpacity(0.1)
                                  : Colors.transparent,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  iconItem.iconData,
                                  size: 32,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                                const SizedBox(height: 4),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    iconItem.name,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
class IconItem {
  final String name;
  final IconData iconData;
  IconItem({required this.name, required this.iconData});
}