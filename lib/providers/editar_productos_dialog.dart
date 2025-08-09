import 'package:facturas_base/models/fun_facturas.dart';
import 'package:facturas_base/providers/productos_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditarProductosDialog extends StatelessWidget {
  const EditarProductosDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar Productos'),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Consumer<ProductosProvider>(
          builder: (context, provider, _) {
            final productosTemp = provider.productosTemp;

            return ListView.builder(
              itemCount: productosTemp.length,
              itemBuilder: (context, index) {
                final producto = productosTemp[index]['producto'] as DataProductos;
                final cantidadTemporal = productosTemp[index]['cantidadTemporal'] as int;
                return ListTile(
                  title: Text(producto.nomPro ?? 'Sin nombre'),
                  subtitle: Text('Cantidad: ${producto.cantProd}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          provider.disminuirCantidad(index);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          provider.aumentarCantidad(index);
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cerrar'),
        )
      ],
    );
  }
}
