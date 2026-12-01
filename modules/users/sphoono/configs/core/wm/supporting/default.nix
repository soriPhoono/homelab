# Desktop applications every window manager setup gets. Each lives in its own
# file as a sub-aspect: den does not merge one aspect's `homeManager` across
# files, so splitting it that way kept only one file's settings.
{ den, ... }:
{
  den.aspects.sphoono.core.wm.supporting = {
    includes = with den.aspects.sphoono.core.wm.supporting; [
      ghostty
      imv
      luciole
      mpv
    ];

    # An aspect with only `includes` is not registered.
    homeManager = _: { };
  };
}
