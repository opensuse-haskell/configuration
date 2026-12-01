module Oracle
  ( -- * Access to Hackage
    addHackageCache, addCabalFileCache, addPreferredVersionsOracle
  , parseCabalFile, hasLibrary, packageRevision
    -- * Configuration
  , PackageSetSpec(..), readPackageSetSpec, addPackageSetSpecOracle
  , addPackageSetOracle, addAvailablePackagesOracle
  , addFlagAssignmentOracle, addEnableTestsOracle, addForcedExecutableOracle, addCompilerOracle, getMaintainer
  )
  where

import Oracle.Hackage
import Oracle.PackageSetSpec
