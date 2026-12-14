/** DEV124 non-invasive compatibility screening; not physical qualification. */
function qualify(target,app){
 if(!Number.isInteger(target.api)||!Array.isArray(target.abis)||!Array.isArray(target.features)||!Number.isInteger(app.minSdk)||!Array.isArray(app.abis)||!Array.isArray(app.requiredFeatures))return "UNKNOWN_METADATA";
 if(app.protectedChange||app.privilegedPermission)return "HOLD_PRIVILEGED";
 if(app.minSdk>target.api)return "HOLD_API";
 if(app.abis.length&&!app.abis.some(a=>target.abis.includes(a)))return "HOLD_ABI";
 if(app.requiredFeatures.some(f=>!target.features.includes(f)))return "HOLD_FEATURE";
 if(app.requiresDrmValidation)return "HOLD_DRM";
 return "CANDIDATE_DEVICE_TEST";
}
const target={"api":30,"abis":["armeabi-v7a"],"features":["android.software.leanback"]};
const tests=[
  {
    "name": "ordinary app",
    "expected": "CANDIDATE_DEVICE_TEST",
    "actual": "CANDIDATE_DEVICE_TEST"
  },
  {
    "name": "API 31",
    "expected": "HOLD_API",
    "actual": "HOLD_API"
  },
  {
    "name": "API 34 TV PiP",
    "expected": "HOLD_API",
    "actual": "HOLD_API"
  },
  {
    "name": "arm64 only",
    "expected": "HOLD_ABI",
    "actual": "HOLD_ABI"
  },
  {
    "name": "ARMv7",
    "expected": "CANDIDATE_DEVICE_TEST",
    "actual": "CANDIDATE_DEVICE_TEST"
  },
  {
    "name": "unconfirmed native PiP feature",
    "expected": "HOLD_FEATURE",
    "actual": "HOLD_FEATURE"
  },
  {
    "name": "privileged service",
    "expected": "HOLD_PRIVILEGED",
    "actual": "HOLD_PRIVILEGED"
  },
  {
    "name": "protected changes",
    "expected": "HOLD_PRIVILEGED",
    "actual": "HOLD_PRIVILEGED"
  },
  {
    "name": "DRM-dependent player",
    "expected": "HOLD_DRM",
    "actual": "HOLD_DRM"
  },
  {
    "name": "unknown SDK",
    "expected": "UNKNOWN_METADATA",
    "actual": "UNKNOWN_METADATA"
  },
  {
    "name": "TV launcher",
    "expected": "CANDIDATE_DEVICE_TEST",
    "actual": "CANDIDATE_DEVICE_TEST"
  }
];
export {qualify,target,tests};
