"""Version definitions for addlicense tool."""

# Default version of addlicense to use
DEFAULT_VERSION = "v1.2.0"

# Available versions and their checksums
VERSIONS = {
    "v1.2.0": {
        "linux_amd64": {
            "url": "https://github.com/google/addlicense/releases/download/v1.2.0/addlicense_v1.2.0_Linux_x86_64.tar.gz",
            "sha256": "6924296771234b1ba6c969e109b4459cff75e15b259676b61df874a92734b242",
        },
        "linux_arm64": {
            "url": "https://github.com/google/addlicense/releases/download/v1.2.0/addlicense_v1.2.0_Linux_arm64.tar.gz",
            "sha256": "b14dde867a6dbcd41fdf45096831bc0f6500bf0134693d38c56701e179f3f353",
        },
        "darwin_amd64": {
            "url": "https://github.com/google/addlicense/releases/download/v1.2.0/addlicense_v1.2.0_macOS_x86_64.tar.gz",
            "sha256": "335b47a28bab66e39494222f711c22b140d14d6f6d0a08ab9ea7c6f315588c83",
        },
        "darwin_arm64": {
            "url": "https://github.com/google/addlicense/releases/download/v1.2.0/addlicense_v1.2.0_macOS_arm64.tar.gz",
            "sha256": "0597305c619f7349748e830e38322dbe7d13cf86cf415b289c70f5cecbb4bf63",
        },
        "windows_amd64": {
            "url": "https://github.com/google/addlicense/releases/download/v1.2.0/addlicense_v1.2.0_Windows_x86_64.zip",
            "sha256": "fe4f4a54daa4a750ffa7d1b0da471d077ac24f09d04d7c1f307e7b7950969d25",
        },
    },
}

def get_platform_info(version, os_name, arch):
    """Get platform-specific information for a version.
    
    Args:
        version: The version string (e.g., "v1.2.0")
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
        version: The version string (e.g., "v1.1.1")
    
    Returns:
        List of platform strings (e.g., ["linux_amd64", "darwin_amd64"])
    """
    if version not in VERSIONS:
        return []
    
    return list(VERSIONS[version].keys())

