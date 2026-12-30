let
  everforestDarkHard = {
    base00 = "#272e33";
    base01 = "#2e383c";
    base02 = "#414b50";
    base03 = "#859289";
    base04 = "#9da9a0";
    base05 = "#d3c6aa";
    base06 = "#e4e1cd";
    base07 = "#fdf6e3";
    base08 = "#7fbbb3";
    base09 = "#d699b6";
    base0A = "#dbbc7f";
    base0B = "#83c092";
    base0C = "#e69875";
    base0D = "#a7c080";
    base0E = "#e67e80";
    base0F = "#4c3743";
  };

  mkPalette = colors: {
    defaultBackground = colors.base00;
    lighterBackground = colors.base01;
    selectionBackground = colors.base02;
    comments = colors.base03;
    darkForeground = colors.base04;
    defaultForeground = colors.base05;
    lightForeground = colors.base06;
    lightBackground = colors.base07;
    variables = colors.base08;
    integers = colors.base09;
    classes = colors.base0A;
    strings = colors.base0B;
    support = colors.base0C;
    functions = colors.base0D;
    keywords = colors.base0E;
    deprecated = colors.base0F;
  };
in
{
  inherit everforestDarkHard mkPalette;
}
