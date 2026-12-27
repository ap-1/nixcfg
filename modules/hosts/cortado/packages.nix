{
  unfree = [
    "mos"
    "shottr"
  ];

  flake.modules.homeManager.cortado = { pkgs, ... }: {
    home.packages = with pkgs; [
      ffmpeg-headless
      yt-dlp

      # applications
      shottr
      iina
      monitorcontrol
      mos
      scroll-reverser
      sunshine
    ];
  };
}
