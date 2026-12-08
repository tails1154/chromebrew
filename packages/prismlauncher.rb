require 'package'

class Prismlauncher < Package
  description 'Prism Launcher - manage Minecraft instances, mods and accounts'
  homepage 'https://prismlauncher.org/'
  version '12.0.0'
  license 'GPL-3'
  compatibility 'aarch64'
  source_url "https://github.com/PrismLauncher/PrismLauncher/releases/download/#{version}/PrismLauncher-Linux-aarch64-Qt6-Portable-#{version}.tar.gz"
  source_sha256 'df960be5d604f82c8d5a7f96f5f46d7365adfb252e2e800dcbdb767abf8bc648'

  depends_on 'sommelier' => :logical

  no_compile_needed
  no_shrink

  def self.install
    appdir = "#{CREW_DEST_PREFIX}/share/prismlauncher"
    FileUtils.mkdir_p [appdir, "#{CREW_DEST_PREFIX}/bin", "#{CREW_DEST_PREFIX}/share/applications"]

    # Keep the bundled Qt libraries and the executable together, as in the
    # official portable release, instead of relying on Chromebrew's Qt.
    FileUtils.cp_r Dir['*'], appdir

    # This installation location is not writable by the regular user.
    # Disable portable mode so instances are stored under the user's home.
    FileUtils.rm_f "#{appdir}/portable.txt"
    FileUtils.rm_f "#{appdir}/bin/portable.txt"

    File.write "#{CREW_DEST_PREFIX}/bin/prismlauncher", <<~SH
      #!/bin/sh
      basedir="#{CREW_PREFIX}/share/prismlauncher"
      for bin in "$basedir/bin/prismlauncher" "$basedir/bin/PrismLauncher" "$basedir/prismlauncher" "$basedir/AppRun"; do
        if [ -x "$bin" ]; then
          exec "$bin" "$@"
        fi
      done
      echo 'Prism Launcher executable missing from portable archive.' >&2
      exit 127
    SH
    FileUtils.chmod 0o755, "#{CREW_DEST_PREFIX}/bin/prismlauncher"

    File.write "#{CREW_DEST_PREFIX}/share/applications/org.prismlauncher.PrismLauncher.desktop", <<~DESKTOP
      [Desktop Entry]
      Type=Application
      Name=Prism Launcher
      GenericName=Minecraft Launcher
      Comment=Manage and launch Minecraft instances
      Exec=prismlauncher %U
      Icon=org.prismlauncher.PrismLauncher
      Terminal=false
      Categories=Game;
      StartupNotify=true
    DESKTOP

    # Register bundled icons in the standard desktop icon search path.
    icon_root = "#{appdir}/share/icons/hicolor"
    if Dir.exist?(icon_root)
      Dir.glob("#{icon_root}/**/*").each do |src|
        next unless File.file?(src)

        dst = "#{CREW_DEST_PREFIX}/share/icons/hicolor/#{src.delete_prefix("#{icon_root}/")}"
        FileUtils.mkdir_p File.dirname(dst)
        FileUtils.cp src, dst
      end
    end
  end
end
