# PaintBrush 5

PaintBrush 5 is an ActionScript 3 / Adobe AIR drawing application for creating and decorating cartoon-style caricatures. Its brushes, backgrounds, colors and buttons are configured through `config.xml`, and the finished image can be saved, printed or sent by e-mail.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security reasons, some parts of the project may have been edited or removed: credentials, private e-mail addresses, private domains and personal filesystem paths in configuration files were replaced with `XXX-XXX-XXX`.

## Requirements / How to run

- Language: ActionScript 3 (AS3); Adobe AIR application descriptor `PaintBrush-app.xml` (AIR 19 namespace).
- Main sources: `PaintBrush.as`, `boton.as`, `botonColor.as`, `botonBorde.as`, `botonPincel.as`, `Gota.as`, `MenuInicial.as`, `MenuInicialJSP.as`, `Teclado.as`, `Dialog.as`, `panelFondo.as` and the Flash authoring file `PaintBrush.fla`.
- Bundled libraries: Adobe `com/adobe/*`, SMTPMailer (`org/bytearray/*`), plus `as3corelib.swc`, `greensock.swc`, `flashflowfactory.swc` and `SMTPMailer.swc`.
- Toolchain: Adobe Flash Professional/Animate (or Flash Builder) with an AIR SDK to compile the sources into `PaintBrush.swf`; `PaintBrush-app.xml` packages that SWF as a desktop AIR application.
- Run: open `PaintBrush.swf` with a compatible Flash Player, or install/run `PaintBrush.app` with the Adobe AIR runtime. `config.xml` beside the SWF defines the interface; `body.txt` is the e-mail template.
- Target environment: Windows/macOS with Adobe AIR; `entrega/PaintBrush.apk` is an Android build of version 4.2.

## Disclaimer

The software is provided "as is", without warranty of any kind. No liability is accepted for errors, data loss or damages that may result from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

## Additional notes

Third-party sources and utilities kept under `docs/`, `com/` and `org/` are included as references for the original project and remain subject to their own licenses. The e-mail accounts, servers and passwords that appeared in the configuration files were real-looking values and are no longer valid; if you experiment locally, supply your own settings in `XXX-XXX-XXX` placeholders.

---

# PaintBrush 5

PaintBrush 5 es una aplicación de dibujo en ActionScript 3 / Adobe AIR para crear y decorar caricaturas de estilo cartoon. Los pinceles, fondos, colores y botones se configuran mediante `config.xml` y la imagen terminada se puede guardar, imprimir o enviar por correo electrónico.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad, es posible que algunas partes se encuentren editadas o eliminadas: credenciales, direcciones de correo privadas, dominios privados y rutas personales de los archivos de configuración se sustituyeron por `XXX-XXX-XXX`.

## Requisitos / Cómo ejecutar

- Lenguaje: ActionScript 3 (AS3); descriptor de aplicación Adobe AIR `PaintBrush-app.xml` (espacio de nombres AIR 19).
- Fuentes principales: `PaintBrush.as`, `boton.as`, `botonColor.as`, `botonBorde.as`, `botonPincel.as`, `Gota.as`, `MenuInicial.as`, `MenuInicialJSP.as`, `Teclado.as`, `Dialog.as`, `panelFondo.as` y el archivo de autoría Flash `PaintBrush.fla`.
- Bibliotecas incluidas: `com/adobe/*` de Adobe, SMTPMailer (`org/bytearray/*`), además de `as3corelib.swc`, `greensock.swc`, `flashflowfactory.swc` y `SMTPMailer.swc`.
- Herramientas: Adobe Flash Professional/Animate (o Flash Builder) con un SDK de AIR para compilar las fuentes en `PaintBrush.swf`; `PaintBrush-app.xml` empaqueta ese SWF como aplicación de escritorio AIR.
- Ejecución: abrir `PaintBrush.swf` con un reproductor Flash compatible, o instalar/ejecutar `PaintBrush.app` con el entorno de ejecución Adobe AIR. `config.xml`, junto al SWF, define la interfaz; `body.txt` es la plantilla del correo.
- Entorno objetivo: Windows/macOS con Adobe AIR; `entrega/PaintBrush.apk` es una compilación Android de la versión 4.2.

## Aviso

El software se proporciona «tal cual», sin ningún tipo de garantía. No se acepta responsabilidad alguna por errores, pérdida de datos o daños que puedan producir su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).

## Notas adicionales

Los códigos y utilidades de terceros conservados en `docs/`, `com/` y `org/` se incluyen como referencia del proyecto original y siguen sujetos a sus propias licencias. Las cuentas, servidores y contraseñas que aparecían en los archivos de configuración parecían reales y ya no son válidos; si experimentas localmente, introduce tus propios ajustes en los marcadores `XXX-XXX-XXX`.
