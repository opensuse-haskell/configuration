# AGENTS.md

This project maintains a set of Haskell packages for openSUSE Tumbleweed. The
packages are generated programmatically from a downloaded copy of the Hackage
database located at `~/.cabal/packages/hackage.haskell.org/01-index.tar`. This
is accomplished by executing the command:

    cabal run cabal2obs

If successful, this populates the `_build` directory with one package set per
supported compiler. Currently, the compiler we use is ghc-9.14.x. Inside of
that directory, e.g. `_build/ghc-9.14.x` are the available packages -- one per
directory. Those packages are OBS builds and they are checked into the public
OBS project

    https://build.opensuse.org/project/show/devel:languages:haskell:ghc-9.14.x

from where they are propagated into the openSUSE Tumbleweed distribution
automatically at regular intervals.

To rebuild any specific package, say `ghc-tls`, run:

    cabal run cabal2obs -- _build/ghc-9.14.x/ghc-tls/ghc-tls.spec

To compile any individual package, run `osc build` in its generated package
directory. This works, however, only on hosts that have `/usr/bin/build`. Hosts
that lack this tool can use the `tw-dev` connection to run builds instead. The
machine shares the project disk with the local host, so absolute project paths
are identical on both machines; no source synchronization is needed.

Every package set contains a small number of builds that are *not* generated,
namely: `cabal-install`, `ghc`, `ghc-bootstrap`, `ghc-bootstrap-helpers`,
`ghc-rpm-macros`, and `hadrian`. Those packages are maintained manually and the
build system does not touch them in anyway.

## cabal-install

We want to ship the latest version of `cabal-install`, but it usually requires
a newer `Cabal` library than ghc ships. Therefore, `cabal-install` is not part
of the generated package set. Its build bundles the libraries it needs:

- the libraries that ghc ships in versions too old for `cabal-install`
  (`Cabal`, `Cabal-syntax`, `semaphore-compat`), and every library that has to
  be built against them (e.g. `cabal-install-solver`, `hackage-security`,
  `hooks-exe`), and
- every library that nothing but `cabal-install` uses (e.g. `HTTP`, `tar`,
  `resolv`).

The spec file builds all bundled libraries into a private package database
and links them statically into the `cabal` executable; none of them is
installed. All other dependencies come from the package set as usual.

To check whether the bundle is up to date, run:

    tools/solve-cabal-install [cabal-install-VERSION]

The script resolves the latest `cabal-install` (or the given version) against
the core packages and the package set in `conf/default-package-set.yaml`, and
compares the resulting plan with the tarballs in
`_build/ghc-9.14.x/cabal-install`. It reports bundled libraries that need an
update, are missing, or are no longer needed. It exits with 0 if the bundle
matches the plan, with 1 if it differs, and with 2 if there is no install
plan at all, e.g. because a package set update moved a shared dependency
beyond the bounds of `cabal-install`.

To update the bundle, edit `cabal-install.spec` by hand: the `%global *_ver`
definitions, the `%global bundled` list (which is in build order), the
`Source` lines, the per-package configure flags in `%build`, the license tag,
and the `BuildRequires` of the dependencies that come from the package set.
Bundled packages that have a Hackage revision need their revised `.cabal` file
as an additional source. Then build the package with `osc build`.

Cabal and `cabal-install` 3.18.x exclude `process-1.6.26.1`, the version ghc
9.14.1 ships, because it segfaults on macOS
(https://github.com/haskell/cabal/issues/11465). The spec patches that bound
away with `cabal-tweak-dep-ver`. `tools/solve-cabal-install` therefore lets
the solver choose any `process` version, but it doesn't consider `process` a
bundled library.

The flags in `tools/solve-cabal-install` must match the flags in the spec
file. The old configuration of the generated `cabal-install` build, i.e. the
`forced-executables` entry and the patches in `patches/common/cabal-install`,
is kept for the time when `cabal-install` becomes a generated package again.
