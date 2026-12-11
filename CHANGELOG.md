cat << 'EOF' > CHANGELOG.md
## 1.0.0

* Initial release of `network_monitor`.
  EOF

git add LICENSE CHANGELOG.md lib/core/theme/status.dart pubspec.yaml
git commit -m "chore: add MIT license and changelog for 1.0.0"
git push
dart pub publish --dry-run