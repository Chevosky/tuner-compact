# Política de ejecución de Turner · 29/11/2026

La rama `compact-intel` se compila y valida localmente. GitHub Actions no está autorizado para este proyecto; Digital Momentum es el único proyecto con CI remoto autorizado actualmente.

Los diez workflows heredados/específicos fueron retirados de `.github/workflows/` y preservados como referencias inertes en `docs/archive/actions-20261129/`. No restaurarlos, despacharlos ni crear reemplazos remotos sin autorización expresa nueva.

Para la candidata Intel usar, en un Mac Intel con las dependencias ya instaladas:

```sh
bash scripts/run-turner-local-checks.command
```

Ese runner ejecuta las pruebas de release, las pruebas offline del puente r3, los tests Rust relevantes, la construcción Intel/Big Sur y la prueba del actualizador contra el paquete recién construido. No publica tags, releases ni feeds.

El código web, egui, seguridad y deploy heredados del fork se conservan. Retirar los workflows no elimina esas funciones del producto. No modificar upstream por esta política.

No publicar, cambiar feeds, crear tags, instalar, rotar credenciales ni alterar versiones por inferencia. Registrar siempre SHA y resultados realmente ejecutados. No usar DOT.
