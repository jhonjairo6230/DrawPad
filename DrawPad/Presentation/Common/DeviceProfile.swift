import SwiftUI

/// Cómo se adapta la app al dispositivo, sin cambiar lo que se puede hacer.
///
/// En el iPhone se puede lo mismo que en el iPad (ver docs/adr/0026), pero no
/// hay Apple Pencil y la pantalla es pequeña: se dibuja con el dedo desde el
/// principio, la hoja empieza ajustada al ancho y la barra del lienzo junta
/// sus acciones en menos botones. Lo decide ``AppContainer`` y lo reparte por
/// el entorno de SwiftUI.
enum DeviceProfile: Equatable {
    case tablet
    case phone

    /// Sin Pencil, el dedo dibuja desde el principio ("Dibujar con el dedo"
    /// encendido); dos dedos desplazan y amplían.
    var drawsWithFingerByDefault: Bool { self == .phone }

    /// La hoja empieza ajustada al ancho de la pantalla.
    var fitsPagesToWidth: Bool { self == .phone }

    /// La barra del lienzo junta deshacer, papel y compartir en menús, para
    /// que quepa junto al título.
    var usesCompactToolbar: Bool { self == .phone }
}

private struct DeviceProfileKey: EnvironmentKey {
    static let defaultValue = DeviceProfile.tablet
}

extension EnvironmentValues {
    var device: DeviceProfile {
        get { self[DeviceProfileKey.self] }
        set { self[DeviceProfileKey.self] = newValue }
    }
}
