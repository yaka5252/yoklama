import 'package:get_it/get_it.dart';
import 'package:yoklama_uygulamasi/pages/ogrenci/ogrenci_services/ogrenci_hafta_service.dart';
import 'package:yoklama_uygulamasi/pages/ogrenci/ogrenci_services/ogrenci_sinif_services.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_services/ogretmen_hafta_service.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_services/ogretmen_ogrenci_services.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_services/ogretmen_sinif_services.dart';
import 'package:yoklama_uygulamasi/services/firebase_auth_services.dart';
import 'package:yoklama_uygulamasi/services/firestore_user_services.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

final GetIt locator = GetIt.instance;
void setupLocator() {
  locator.registerLazySingleton<FirebaseAuthServices>(
    () => FirebaseAuthServices(),
  );

  locator.registerLazySingleton<FirestoreUserServices>(
    () => FirestoreUserServices(),
  );
  locator.registerLazySingleton<OgretmenSinifServices>(
    () => OgretmenSinifServices(),
  );
  locator.registerLazySingleton<UserProvider>(() => UserProvider());

  locator.registerLazySingleton<OgretmenOgrenciServices>(
    () => OgretmenOgrenciServices(),
  );
  locator.registerLazySingleton<OgretmenHaftaService>(
    () => OgretmenHaftaService(),
  );

  locator.registerLazySingleton<OgrenciSinifServices>(
    () => OgrenciSinifServices(),
  );
  locator.registerLazySingleton<OgrenciHaftaService>(
    () => OgrenciHaftaService(),
  );
}
