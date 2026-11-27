final: prev: {
  equicord = prev.equicord.overrideAttrs (oldAttrs: rec {
    customPlugins = fetchGit {
      url = "https://git.lillypond.name/dmoeller/Equibop-Plugins";
      rev = "cc8268d4b123e87d1a6079bdf54ac2e79cd5c03f";
    };

    _oldSrc = oldAttrs.src;

    src = prev.runCommand "equicord-src-with-plugins" { } ''
      mkdir -p $out
      cp -r ${oldAttrs.src}/* $out/
      chmod -R u+w $out
      mkdir -p $out/src/userplugins
      cp -r ${customPlugins}/plugins/. $out/src/userplugins/.
      ls -al $out/src/userplugins/languageTool
    '';

    env = (oldAttrs.env or { }) // {
      EQUICORD_REMOTE = "${_oldSrc.owner}/${_oldSrc.repo}";
      EQUICORD_HASH = "${_oldSrc.tag}";
    };

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/equicord-custom
      cp -r dist/* $out/share/equicord-custom/.
      runHook postInstall
    '';
  });
}
