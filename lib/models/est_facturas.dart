import 'package:facturas_base/models/fun_facturas.dart';
import 'package:facturas_base/providers/editar_productos_dialog.dart';
import 'package:facturas_base/providers/productos_provider.dart';
import 'package:facturas_base/utils/utilis.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class FacturaScreen extends StatefulWidget {
  const FacturaScreen({super.key});

  void _abrirEditarProductos(BuildContext context, List<DataProductos> productosOriginales) {
    final productosProvider = Provider.of<ProductosProvider>(context, listen: false);
    productosProvider.cargarProductos(productosOriginales);

    showDialog(
      context: context,
      builder: (_) => const EditarProductosDialog(),
    );
  }

  @override
  State<FacturaScreen> createState() => _FacturaScreenState();
}

class _FacturaScreenState extends State<FacturaScreen> {
  bool cargando = true;

  final List<String> nombreBotones = [
    'Todos',
    'Cobrados',
    'No cobrados',
    'Credito',
    'Contado',
    'Devoluciones',
  ];
  String filtroActual = 'Todos';
  List<DataProductos> productosFiltrados = [];
  List<DataFactura> facturasFiltradas = [];
  final TextEditingController controllerBusqueda = TextEditingController();
  String textoBusqueda = '';

  @override
  void initState() {
    super.initState();
    cargarFacturas();
    controllerBusqueda.addListener(() {
      setState(() {
        textoBusqueda = controllerBusqueda.text;
        aplicarFiltro(filtroActual);
      });
    });
  }
    void cargarFacturas() async {
      List<DataFactura> facturas = await obtenerFacturas();
      setState(() {
        facturasFiltradas = facturas;
        cargando = false;
      });
    }

    @override
    void dispose() {
      controllerBusqueda.dispose();
      super.dispose();
  }
  

  void aplicarFiltro(String filtro) {
    filtroActual = filtro;

    List<DataFactura> temp = listaFactura;

    switch (filtro) {
      case 'Credito':
        temp = temp.where((f) => f.tipFact == false).toList();
        break;
      case 'Contado':
        temp = temp.where((f) => f.tipFact == true).toList();
        break;
      case 'Todos':
      default:
        break;
    }
    if (textoBusqueda.isNotEmpty) {
      temp = temp
          .where(
            (f) =>
                f.numFact != null &&
                f.numFact!.toLowerCase().contains(textoBusqueda.toLowerCase()),
          )
          .toList();
    }
    setState(() {
      facturasFiltradas = temp;
    });
  }

  // Funciones para calcular valores por producto individual
  double totalNetoProducto(DataProductos producto) {
    return producto.cantProd! * producto.preProd!;
  }

  double ivaProducto(DataProductos producto) {
    final subT =
        producto.cantProd! * producto.preProd! * (1 - producto.desProd!);
    return subT * producto.ivaProd!;
  }

  double descuentoProducto(DataProductos producto) {
    return producto.cantProd! * producto.preProd! * producto.desProd!;
  }

  double subtotalProducto(DataProductos producto) {
    final subT =
        producto.cantProd! * producto.preProd! * (1 - producto.desProd!);
    return subT * (1 + producto.ivaProd!);
  }

  double totalProductoConCondicion(
    DataProductos producto,
    bool aplicarDescuento,
  ) {
    final descuento = aplicarDescuento ? producto.desProd! : 0.0;
    final subT = producto.cantProd! * producto.preProd! * (1 - descuento);
    return subT * (1 + producto.ivaProd!);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(0, 251, 253, 253),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(9.0),
          child: Image.asset('assets/img/image.png', width: 22),
        ),
        title: Center(child: Text('Pickings Transportadores')),
        actions: [
          // Boton de salir
          IconButton(
            icon: Icon(Icons.exit_to_app),
            onPressed: () {
              // Action for settings button
            },
          ),
        ],
      ),
      body: cargando
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controllerBusqueda,
                    decoration: InputDecoration(
                      labelText: 'Busqueda por numero de factura',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: nombreBotones.map((nombre) {
                        final bool esActivo = nombre == filtroActual;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ElevatedButton(
                            onPressed: () => aplicarFiltro(nombre),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: esActivo
                                  ? Colors.blueGrey
                                  : const Color.fromARGB(255, 146, 170, 190),
                              foregroundColor: esActivo
                                  ? Colors.white
                                  : Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                            ),
                            child: Text(nombre),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: ListView.builder(
                      itemCount: facturasFiltradas.length,
                      itemBuilder: (context, index) {
                        final factura = facturasFiltradas[index];
                        final totalInicial = totalNeto(factura.numFact!);
                        final total = totalFactura(factura.numFact!);
                        final iva = ivaFactura(factura.numFact!);
                        final desc = descuFactura(factura.numFact!);
                        final totalCound = totalFacturaConCondicion(
                          factura.numFact!,
                        );

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12.0,
                              horizontal: 16.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cliente: ${factura.nomCliFact}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text('Factura: ${factura.numFact}'),
                                Text('Id Cliente: ${factura.idClie}'),
                                Text(
                                  'Tipo: ${factura.tipFact == true ? "Contado" : "Credito"}',
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      // Crear una copia temporal de los productos para manejar las cantidades
                                      List<Map<String, dynamic>> productosTemp =
                                          factura.products!
                                              .map(
                                                (producto) => {
                                                  'producto': producto,
                                                  'cantidadTemporal':
                                                      producto.cantProd ?? 0,
                                                },
                                              )
                                              .toList();

                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return StatefulBuilder(
                                            builder: (context, setDialogState) {
                                              return AlertDialog(
                                                title: Text(
                                                  'Detalle de Productos - Factura ${factura.numFact}',
                                                ),
                                                content: Container(
                                                  width: double.maxFinite,
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Flexible(
                                                        child: ListView.builder(
                                                          shrinkWrap: true,
                                                          itemCount:
                                                              productosTemp
                                                                  .length,
                                                          itemBuilder: (context, index) {
                                                            final productoMap =
                                                                productosTemp[index];
                                                            final producto =
                                                                productoMap['producto']
                                                                    as DataProductos;
                                                            final cantidadActual =
                                                                productoMap['cantidadTemporal']
                                                                    as int;
                                                            final aplicarDescuento =
                                                                !(factura
                                                                        .tipFact ??
                                                                    true);

                                                            // Crear un producto temporal con la cantidad modificada para los cálculos
                                                            final productoTemporal = DataProductos(
                                                              nomPro: producto
                                                                  .nomPro,
                                                              numFact: producto
                                                                  .numFact,
                                                              numProd: producto
                                                                  .numProd,
                                                              cantProd:
                                                                  cantidadActual,
                                                              preProd: producto
                                                                  .preProd,
                                                              desProd: producto
                                                                  .desProd,
                                                              ivaProd: producto
                                                                  .ivaProd,
                                                            );

                                                            return Card(
                                                              margin:
                                                                  EdgeInsets.only(
                                                                    bottom: 12,
                                                                  ),
                                                              color:
                                                                  Colors.white,
                                                              elevation: 2,
                                                              child: Padding(
                                                                padding:
                                                                    EdgeInsets.all(
                                                                      12,
                                                                    ),
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    // Nombre del producto
                                                                    Text(
                                                                      producto.nomPro ??
                                                                          'Producto sin nombre',
                                                                      style: TextStyle(
                                                                        fontSize:
                                                                            16,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                        color: const Color.fromARGB(
                                                                          255,
                                                                          3,
                                                                          3,
                                                                          3,
                                                                        ), // color del nomPro
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                      height:
                                                                          12,
                                                                    ),

                                                                    // Controles de cantidad
                                                                    Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        Row(
                                                                          children: [
                                                                            // Botón de disminuir
                                                                            GestureDetector(
                                                                              onTap:
                                                                                  cantidadActual >
                                                                                      0
                                                                                  ? () {
                                                                                      setDialogState(
                                                                                        () {
                                                                                          productosTemp[index]['cantidadTemporal'] =
                                                                                              cantidadActual -
                                                                                              1;
                                                                                        },
                                                                                      );
                                                                                    }
                                                                                  : null,
                                                                              child: Container(
                                                                                width: 28,
                                                                                height: 28,
                                                                                decoration: BoxDecoration(
                                                                                  shape: BoxShape.circle,
                                                                                  color:
                                                                                      cantidadActual >
                                                                                          0
                                                                                      ? Colors.blueGrey[400]
                                                                                      : Colors.blueGrey[800],
                                                                                ),
                                                                                child: const Icon(
                                                                                  Icons.remove,
                                                                                  color: Colors.white,
                                                                                  size: 18,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                            const SizedBox(
                                                                              width: 16,
                                                                            ),
                                                                            // Mostrar cantidad
                                                                            GestureDetector(
                                                                              onTap: () {
                                                                                final controllerCanidad = TextEditingController(
                                                                                  text: cantidadActual.toString(),
                                                                                );
                                                                                showDialog(
                                                                                  context: context,
                                                                                  builder:
                                                                                      (
                                                                                        context,
                                                                                      ) {
                                                                                        return AlertDialog(
                                                                                          title: const Text(
                                                                                            'Editar cantidad',
                                                                                          ),
                                                                                          content: TextField(
                                                                                            controller: controllerCanidad,
                                                                                            keyboardType: TextInputType.number,
                                                                                            inputFormatters: [
                                                                                              FilteringTextInputFormatter.digitsOnly,
                                                                                            ], // valida que sean solo numeros
                                                                                            decoration: const InputDecoration(
                                                                                              labelText: 'Nueva cantidad',
                                                                                              border: OutlineInputBorder(),
                                                                                            ),
                                                                                          ),
                                                                                          actions: [
                                                                                            TextButton(
                                                                                              onPressed: () => Navigator.of(
                                                                                                context,
                                                                                              ).pop(),
                                                                                              child: const Text(
                                                                                                'Cancelar',
                                                                                              ),
                                                                                            ),
                                                                                            ElevatedButton(
                                                                                              onPressed: () {
                                                                                                final nuevaCantidad = int.tryParse(
                                                                                                  controllerCanidad.text,
                                                                                                );
                                                                                                final cantidadMaxima =
                                                                                                    producto.cantProd ??
                                                                                                    0;

                                                                                                if (nuevaCantidad ==
                                                                                                        null ||
                                                                                                    nuevaCantidad <
                                                                                                        0) {
                                                                                                  ScaffoldMessenger.of(
                                                                                                    context,
                                                                                                  ).showSnackBar(
                                                                                                    const SnackBar(
                                                                                                      content: Text(
                                                                                                        'Cantidad invalidad',
                                                                                                      ),
                                                                                                      backgroundColor: Colors.red,
                                                                                                    ),
                                                                                                  );
                                                                                                  return;
                                                                                                }
                                                                                                if (nuevaCantidad >
                                                                                                    cantidadMaxima) {
                                                                                                  ScaffoldMessenger.of(
                                                                                                    context,
                                                                                                  ).showSnackBar(
                                                                                                    SnackBar(
                                                                                                      content: Text(
                                                                                                        'La cantidad no puede ser mayor a $cantidadMaxima',
                                                                                                      ),
                                                                                                      backgroundColor: Colors.orange,
                                                                                                    ),
                                                                                                  );
                                                                                                  return;
                                                                                                }
                                                                                                setDialogState(
                                                                                                  () {
                                                                                                    productosTemp[index]['cantidadTemporal'] = nuevaCantidad;
                                                                                                  },
                                                                                                );
                                                                                                Navigator.of(
                                                                                                  context,
                                                                                                ).pop();
                                                                                              },
                                                                                              child: const Text(
                                                                                                'Aceptar',
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        );
                                                                                      },
                                                                                );
                                                                              },
                                                                              child: Container(
                                                                                padding: EdgeInsets.symmetric(
                                                                                  horizontal: 16,
                                                                                  vertical: 8,
                                                                                ),
                                                                                decoration: BoxDecoration(
                                                                                  color: Colors.transparent,
                                                                                  border: Border.all(
                                                                                    color: Colors.grey[400]!,
                                                                                    width: 1.5,
                                                                                  ),
                                                                                  borderRadius: BorderRadius.circular(
                                                                                    12,
                                                                                  ),
                                                                                ),
                                                                                alignment: Alignment.center,
                                                                                child: Text(
                                                                                  cantidadActual.toString(),
                                                                                  style: const TextStyle(
                                                                                    fontSize: 16,
                                                                                    fontWeight: FontWeight.w600,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                            // Botón de aumentar
                                                                            const SizedBox(
                                                                              width: 16,
                                                                            ),
                                                                            GestureDetector(
                                                                              onTap:
                                                                                  cantidadActual <
                                                                                      (producto.cantProd ??
                                                                                          0)
                                                                                  ? () {
                                                                                      setDialogState(
                                                                                        () {
                                                                                          productosTemp[index]['cantidadTemporal'] =
                                                                                              cantidadActual +
                                                                                              1;
                                                                                        },
                                                                                      );
                                                                                    }
                                                                                  : null,
                                                                              child: Container(
                                                                                width: 28,
                                                                                height: 28,
                                                                                decoration: BoxDecoration(
                                                                                  shape: BoxShape.circle,
                                                                                  color:
                                                                                      cantidadActual <
                                                                                          (producto.cantProd ??
                                                                                              0)
                                                                                      ? Colors.blueGrey[400]
                                                                                      : Colors.blueGrey[800],
                                                                                ),
                                                                                child: const Icon(
                                                                                  Icons.add,
                                                                                  color: Colors.white,
                                                                                  size: 16,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),

                                                                    SizedBox(height:12),

                                                                    // Información de costos
                                                                    Container(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                            12,
                                                                          ),
                                                                      decoration: BoxDecoration(
                                                                        color: Colors
                                                                            .white,
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                              8,
                                                                            ),
                                                                      ),
                                                                      child: Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          Text(
                                                                            'Total Neto: ${Utils.formatCOP(totalNetoProducto(productoTemporal))}',
                                                                          ),
                                                                          SizedBox(
                                                                            height:
                                                                                4,
                                                                          ),
                                                                          Text(
                                                                            'IVA: ${Utils.formatCOP(ivaProducto(productoTemporal))}',
                                                                          ),
                                                                          SizedBox(
                                                                            height:
                                                                                4,
                                                                          ),
                                                                          Text(
                                                                            'Descuento: ${Utils.formatCOP(descuentoProducto(productoTemporal))}',
                                                                          ),
                                                                          SizedBox(
                                                                            height:
                                                                                4,
                                                                          ),
                                                                          Text(
                                                                            'Subtotal: ${Utils.formatCOP(subtotalProducto(productoTemporal))}',
                                                                          ),
                                                                          // linea
                                                                          if (index <
                                                                              productosTemp.length -
                                                                                  1) ...[
                                                                            SizedBox(
                                                                              height: 8,
                                                                            ),
                                                                            Divider(
                                                                              thickness: 1,
                                                                              color: Colors.grey[300],
                                                                            ),
                                                                          ],
                                                                          Text(
                                                                            'Total: ${Utils.formatCOP(totalProductoConCondicion(productoTemporal, aplicarDescuento))}',
                                                                            style: TextStyle(
                                                                              fontWeight: FontWeight.bold,
                                                                              color: Colors.blueGrey[700],
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    child: const Text(
                                                      'Cancelar',
                                                    ),
                                                    onPressed: () =>
                                                        Navigator.of(
                                                          context,
                                                        ).pop(),
                                                  ),
                                                  ElevatedButton(
                                                    child: const Text(
                                                      'Guardar Cambios',
                                                    ),
                                                    style:
                                                        ElevatedButton.styleFrom(
                                                          backgroundColor: Colors
                                                              .blueGrey[600],
                                                          foregroundColor:
                                                              Colors.white,
                                                        ),
                                                    onPressed: () {
                                                      // Por ejemplo, actualizar las cantidades en tu lista original
                                                      for (
                                                        int i = 0;
                                                        i <
                                                            productosTemp
                                                                .length;
                                                        i++
                                                      ) {
                                                        final nuevaCantidad =
                                                            productosTemp[i]['cantidadTemporal']
                                                                as int;
                                                        // Actualizar la cantidad en el producto original si es necesario
                                                        print(
                                                          'Producto: ${factura.products![i].nomPro}, Nueva cantidad: $nuevaCantidad',
                                                        );
                                                      }
                                                      Navigator.of(
                                                        context,
                                                      ).pop();

                                                      // Mostrar un mensaje de confirmación
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Cantidades actualizadas correctamente',
                                                          ),
                                                          backgroundColor:
                                                              Colors.green,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                      );
                                    },
                                    icon: const Icon(Icons.info_outline),
                                    label: const Text('Info'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blueGrey[600],
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
