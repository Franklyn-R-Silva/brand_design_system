# brand_design_system example

A small Flutter app that depends on
[`brand_design_system`](../) by path.
For now it only shows a placeholder; it becomes the brand catalog as the
package grows.

## Run it

From this `example/` directory:

```bash
# Generate the platform runners once (they are not checked in):
flutter create --platforms=web,android .
rm -f test/widget_test.dart  # the template test targets MyApp, which this app does not have

flutter pub get
flutter run -d chrome
```
