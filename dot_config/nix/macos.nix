{
  inputs,
  pkgs,
  lib,
  ...
}:
let
  #############################################################################
  # 1. macOS Defaults
  #
  # This section is for configuring your macOS system. Have a look at
  # https://nix-darwin.github.io/nix-darwin/manual/
  # for all supported configuration keys on macOS
  #
  #############################################################################
  macosSettings = userName: {

    # Enable alternative shell support in nix-darwin.
    # programs.fish.enable = true;
    programs.zsh.enable = true;

    system.primaryUser = userName;
    security.pam.services.sudo_local.touchIdAuth = true;
    system.defaults = {
      dock.autohide = true; # automatically hide the dock
      dock.mru-spaces = false; # reorganize spaces based on most-recently-used

      finder.AppleShowAllExtensions = true; # show file extensions in the finder
      finder.FXPreferredViewStyle = "Nlsv"; # Change the default finder view. “icnv” = Icon view, “Nlsv” = List view, “clmv” = Column View, “Flwv” = Gallery View The default is icnv.
      finder.CreateDesktop = true; # Whether to show icons on the desktop or not. The default is true.
      finder.FXRemoveOldTrashItems = true; # Remove items in the trash after 30 days. The default is false.
      finder.NewWindowTarget = "Home"; # Change the default folder shown in Finder windows. “Other” corresponds to the value of NewWindowTargetPath. The default is unset (“Recents”). Type: null or one of “Computer”, “OS volume”, “Home”, “Desktop”, “Documents”, “Recents”, “iCloud Drive”, “Other”
      finder.ShowExternalHardDrivesOnDesktop = true; # Whether to show external disks on desktop. The default is true.
      finder.ShowHardDrivesOnDesktop = true; # Whether to show hard disks on desktop. The default is false.
      finder.ShowMountedServersOnDesktop = true; # Whether to show connected servers on desktop. The default is false.
      finder.ShowRemovableMediaOnDesktop = true; # Whether to show removable media (CDs, DVDs and iPods) on desktop. The default is true.
      finder.ShowPathbar = false; # Show path breadcrumbs in finder windows. The default is false.
      finder.ShowStatusBar = false; # Show status bar at bottom of finder windows with item/disk space stats. The default is false.
      finder._FXShowPosixPathInTitle = false; # Whether to show the full POSIX filepath in the window title. The default is false.

      NSGlobalDomain."com.apple.mouse.tapBehavior" = 1; # Configures the trackpad tap behavior. Mode 1 enables tap to click.
      NSGlobalDomain."com.apple.trackpad.forceClick" = false; # Whether to enable trackpad force click.
      NSGlobalDomain.ApplePressAndHoldEnabled = false; # Whether to enable the press-and-hold feature. The default is true.
      NSGlobalDomain.NSDocumentSaveNewDocumentsToCloud = false; # Whether to save new documents to iCloud by default. The default is true.
      NSGlobalDomain.NSWindowShouldDragOnGesture = true; # Whether to enable moving window by holding anywhere with ctrl+cmd + Mouse Click

      hitoolbox.AppleFnUsageType = "Show Emoji & Symbols"; # Chooses what happens when you press the Fn key on the keyboard.
      screencapture.location = "~/Desktop/Screenshots/"; # The filesystem path to which screencaptures should be written.
      screensaver.askForPasswordDelay = 10; # The number of seconds to delay before the password will be required to unlock or stop the screen saver (the grace period).
    };
    system.activationScripts.postActivation.text = ''
      # Disable Force Touch on the touchpad
      sudo -u ${userName} defaults write com.apple.AppleMultitouchTrackpad ForceSuppressed -bool true
      # Following line should allow us to avoid a logout/login cycle after updating
      # the macos configuration
      sudo -u ${userName} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';
  };

  #############################################################################
  # 2. macOS Packages (in addition to ./packages.nix)
  #
  # Add your macOS specific packages and package overlays
  #
  #############################################################################
  macosPackages = {
    environment.systemPackages = with pkgs; [
    ];

    nixpkgs.overlays = [
      # Overlay for macOS but I need access to imports here somehow
    ];

    # environment.systemPackages = with pkgs; [ ];
  };

  #############################################################################
  # 3. Homebrew Casks
  #
  # Configure homebrew
  #
  #############################################################################
  macosCasks = {
    homebrew = {
      enable = true;
      onActivation = {
        autoUpdate = true;
        cleanup = "uninstall";
        upgrade = true;
      };

      # Homebrew cli apps
      brews = [
      ];

      # Graphical Homebrew MacOS apps
      casks = [
        "applite" # Homebrew app store ui
        "appcleaner" # Remove installed macos apps with depending files
        "the-unarchiver"
        "docker" # Docker desktop app
        "visual-studio-code"
        "arc"
        "ghostty"
      ];
    };
  };

  #############################################################################
  # 4. Generische Machine-Config
  #
  # This is boilerplate.
  #
  #############################################################################
  machineConfig =
    userName:
    {
      nix-homebrew = {
        # Install Homebrew under the default prefix
        enable = true;

        # Migrate brew to nix
        autoMigrate = true;

        # Apple Silicon Only: Also install Homebrew under the default Intel
        # prefix for Rosetta 2
        enableRosetta = true;

        # User owning the Homebrew prefix
        user = userName;

        # Optional: Declarative tap management
        taps = {
          "homebrew/homebrew-core" = inputs.homebrew-core;
          "homebrew/homebrew-cask" = inputs.homebrew-cask;
        };

        # Optional: Enable fully-declarative tap management
        #
        # With mutableTaps disabled, taps can no longer be added imperatively
        # with `brew tap`.
        mutableTaps = false;
      };
    }
    // macosSettings userName
    // macosPackages
    // macosCasks;

in
{
  #############################################################################
  # 5. Hosts
  #
  # You need to configure your hosts here. Every host is defined by it's
  # hostname and username. You get the hostname of your machine with `hostname`
  #
  #############################################################################
  hosts = [
    {
      hostname = "<YOUR_HOST_NAME>";
      userName = "<YOUR_USER_NAME>";
      module = { ... }: machineConfig "<YOUR_USER_NAME>";
    }
  ];
}
