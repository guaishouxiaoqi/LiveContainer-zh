#!/bin/sh
set -eu

: "${archive_path:?archive_path must be set}"
: "${scheme:?scheme must be set}"

# Move the Xcode archive's app into the IPA payload.
[ -d "$archive_path.xcarchive/Products/Applications" ] || {
    echo "Xcode archive applications directory is missing" >&2
    exit 1
}
mv "$archive_path.xcarchive/Products/Applications" Payload

# The standard IPA must not include SideStoreSupport.framework.
mkdir tmp
mv Payload/LiveContainer.app/Frameworks/SideStoreSupport.framework ./tmp/
zip -r "$scheme.ipa" Payload -x "._*" -x ".DS_Store" -x "__MACOSX"
mv ./tmp/SideStoreSupport.framework Payload/LiveContainer.app/Frameworks/
rmdir tmp
