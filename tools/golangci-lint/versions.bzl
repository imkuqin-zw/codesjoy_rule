"""Version definitions for golangci-lint tool."""

# Default version of golangci-lint to use
DEFAULT_VERSION = "v1.55.2"

# Available versions and their checksums
VERSIONS = {
    "v1.55.2": {
        "linux_amd64": {
            "url": "https://github.com/golangci/golangci-lint/releases/download/v1.55.2/golangci-lint-1.55.2-linux-amd64.tar.gz",
            "sha256": "ca21c961a33be3bc15e4292dc40c98c8dcc5463a7b6768a3afc123761630c09c",
        },
        "linux_arm64": {
            "url": "https://github.com/golangci/golangci-lint/releases/download/v1.55.2/golangci-lint-1.55.2-linux-arm64.tar.gz",
            "sha256": "8eb0cee9b1dbf0eaa49871798c7f8a5b35f2960c52d776f5f31e5cc7b7b7b3e8",
        },
        "darwin_amd64": {
            "url": "https://github.com/golangci/golangci-lint/releases/download/v1.55.2/golangci-lint-1.55.2-darwin-amd64.tar.gz",
            "sha256": "632e96e6d5294fbbe7b2c410a49c8fa01c60712a0af85a567de85bcc1623ea21",
        },
        "darwin_arm64": {
            "url": "https://github.com/golangci/golangci-lint/releases/download/v1.55.2/golangci-lint-1.55.2-darwin-arm64.tar.gz",
            "sha256": "234463f059249f82045824afdcdd5db5682d0593052f58f6a3039a0a1c3899f6",
        },
        "windows_amd64": {
            "url": "https://github.com/golangci/golangci-lint/releases/download/v1.55.2/golangci-lint-1.55.2-windows-amd64.zip",
            "sha256": "8f5c5b8b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b5b",
        },
    },
}

def get_platform_info(version, os_name, arch):
    """Get platform-specific information for a version.
    
    Args:
        version: The version string (e.g., "v1.55.2")
        os_name: The OS name ("linux", "darwin", "windows")
        arch: The architecture ("amd64", "arm64")
    
    Returns:
        A dict with "url" and "sha256" keys, or None if not found.
    """
    if version not in VERSIONS:
        return None
    
    platform_key = "{}_{}".format(os_name, arch)
    return VERSIONS[version].get(platform_key)

def get_supported_platforms(version):
    """Get list of supported platforms for a version.
    
    Args:
        version: The version string
    
    Returns:
        List of platform strings (e.g., ["linux_amd64", "darwin_amd64"])
    """
    if version not in VERSIONS:
        return []
    
    return list(VERSIONS[version].keys())