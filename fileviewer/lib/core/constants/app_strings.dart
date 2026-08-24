class AppStrings {
  // App name
  static const String appName = 'FileView';
  static const String appVersion = '1.0.0';

  // Navigation labels
  static const String files = 'Files';
  static const String recents = 'Recents';
  static const String bookmarks = 'Bookmarks';
  static const String settings = 'Settings';

  // File manager
  static const String internalStorage = 'Internal Storage';
  static const String quickAccess = 'Quick Access';
  static const String recentFiles = 'Recent Files';
  static const String seeAll = 'See All';
  static const String noFiles = 'No files found';
  static const String emptyFolder = 'This folder is empty';
  static const String emptyFolderSubtitle = 'No files found here';

  // Quick access categories
  static const String downloads = 'Downloads';
  static const String documents = 'Documents';
  static const String images = 'Images';
  static const String videos = 'Videos';
  static const String audio = 'Audio';
  static const String apks = 'APKs';

  // Actions
  static const String open = 'Open';
  static const String share = 'Share';
  static const String delete = 'Delete';
  static const String rename = 'Rename';
  static const String copyPath = 'Copy Path';
  static const String fileDetails = 'File Details';
  static const String addBookmark = 'Bookmark Page';
  static const String jumpToPage = 'Jump to Page';
  static const String fileInfo = 'File Info';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String clear = 'Clear';
  static const String search = 'Search';
  static const String sortBy = 'Sort By';
  static const String view = 'View';

  // PDF Viewer
  static const String loadingPdf = 'Loading PDF...';
  static const String errorLoadingPdf = 'Error loading PDF';
  static const String enterPassword = 'Enter PDF Password';
  static const String passwordHint = 'Password';
  static const String invalidPassword = 'Invalid password';

  // Settings
  static const String appearance = 'Appearance';
  static const String theme = 'Theme';
  static const String light = 'Light';
  static const String dark = 'Dark';
  static const String system = 'System';
  static const String pdfSettings = 'PDF Settings';
  static const String scrollDirection = 'Scroll Direction';
  static const String vertical = 'Vertical';
  static const String horizontal = 'Horizontal';
  static const String nightMode = 'Night Mode';
  static const String fileManagerSettings = 'File Manager';
  static const String defaultView = 'Default View';
  static const String list = 'List';
  static const String grid = 'Grid';
  static const String defaultSort = 'Default Sort';
  static const String name = 'Name';
  static const String date = 'Date';
  static const String size = 'Size';
  static const String type = 'Type';
  static const String showHiddenFiles = 'Show Hidden Files';
  static const String storage = 'Storage';
  static const String permissionStatus = 'Permission Status';
  static const String granted = 'Granted';
  static const String denied = 'Denied';
  static const String managePermission = 'Manage Storage Permission';
  static const String about = 'About';
  static const String rateApp = 'Rate App';
  static const String privacyPolicy = 'Privacy Policy';

  // Permissions
  static const String storagePermission = 'Storage Permission';
  static const String permissionRequired = 'Storage permission is required to browse and view files on your device.';
  static const String grantPermission = 'Grant Permission';

  // Recents
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String thisWeek = 'This Week';
  static const String earlier = 'Earlier';
  static const String noRecentFiles = 'No recent files';
  static const String clearAll = 'Clear All';

  // Bookmarks
  static const String noBookmarks = 'No bookmarks yet';
  static const String bookmarkAdded = 'Bookmark added';
  static const String bookmarkRemoved = 'Bookmark removed';

  // Sort options
  static const List<String> sortOptions = [name, date, size, type];
  static const List<String> viewOptions = [list, grid];
  static const List<String> themeOptions = [light, dark, system];
  static const List<String> scrollOptions = [vertical, horizontal];
}
