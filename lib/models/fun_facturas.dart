import 'package:hive_flutter/hive_flutter.dart';

@HiveType(typeId: 0)
class DataFactura {
  @HiveField(0)
  final String? numPick;
  @HiveField(1)
  final String? numFact; 
  @HiveField(2)
  final String? idClie; 
  @HiveField(3)
  final String? nomCliFact; 
  @HiveField(4)
  final bool? tipFact;
  @HiveField(5)
  final List<DataProductos>? products;

  const DataFactura({
    this.products,
    this.numPick,
    this.numFact,
    this.idClie,
    this.nomCliFact,
    this.tipFact,
  });
}

@HiveType(typeId: 1)
class DataProductos {
  @HiveField(0)
  final String? numFact;
  @HiveField(1)
  final String? numProd;
  @HiveField(2)
  final String? nomPro; // Nombre del producto
  @HiveField(3)
  final int? cantProd;
  @HiveField(4)
  final double? preProd;
  @HiveField(5)
  final double? desProd;
  @HiveField(6)
  final double? ivaProd;

  DataProductos({
    this.nomPro,
    this.numFact,
    this.numProd,
    this.cantProd,
    this.preProd,
    this.desProd,
    this.ivaProd,
  });
  // Calcular total del producto
}

// Guardar Facturas
Future<void> iguardarFactura(DataFactura factura) async {
  var caja = Hive.box('total');
  await caja.put(factura.numFact, {
    'numPick': factura.numPick,
    'numFact': factura.numFact,
    
    'products': factura.products?.map((e) => {
      'numProd': e.numProd,
      'cantProd': e.cantProd,
    }).toList(),
  });
}

// Recuperar Facturas
List<DataFactura> obtenerFacturas() {
  var caja =Hive.box('total');
  List<DataFactura> facturas = [];

  for (var key in caja.keys) {
    var data = caja.get(key) as Map<String, dynamic>;
    facturas.add(
      DataFactura(
        numPick: data['numPick'],
        numFact: data['numFact'],       
        products: (data['products'] as List).map((p) => DataProductos(          
          numProd: p['numProd'],
          cantProd: p['cantProd'],
        )).toList(),
      ));
  }
  return facturas;
}



// Lista de Productos
var listaPros1 = [
  DataProductos(
    nomPro: 'Jabo Fab 300 ml',
    numFact: 'Fact. 0001',
    numProd: '01',
    cantProd: 100,
    preProd: 5000,
    desProd: 0.02,
    ivaProd: 0.19,
  ),
  DataProductos(
    nomPro: 'Aceite Soya 800ml tamaño max 900',
    numFact: 'Fact. 0001',
    numProd: '01',
    cantProd: 4,
    preProd: 2500,
    desProd: 0.02,
    ivaProd: 0.19,
  ),
  DataProductos(
    nomPro: 'Cebolla larga',
    numFact: 'Fact. 0001',
    numProd: '01',
    cantProd: 4,
    preProd: 2500,
    desProd: 0.02,
    ivaProd: 0.19,
  ),
  DataProductos(
    nomPro: 'Aceite Soya 800ml tamaño max 900',
    numFact: 'Fact. 0001',
    numProd: '01',
    cantProd: 4,
    preProd: 2500,
    desProd: 0.02,
    ivaProd: 0.19,
  ),
];

var listaPros2 = [
  DataProductos(
    nomPro: 'Carne de cerdo, pernil 250gr',
    numFact: 'Fact. 0001',
    numProd: '02',
    cantProd: 6,
    preProd: 8700,
    desProd: 0.02,
    ivaProd: 0.19,
  ),
];

// Lista de facturas
var listaFactura = [
  DataFactura(
    numPick: '0001',
    numFact: '001',
    idClie: '2825174',
    nomCliFact: 'Ana Torres',
    tipFact: false,
    products: listaPros1,
  ),

  DataFactura(
    numPick: '0002',
    numFact: '002',
    idClie: '2825175',
    nomCliFact: 'Diego Cadena',
    tipFact: true,
    products: listaPros2,
  ),
];

// fuciones
double totalNetoProducto(DataProductos producto) {
  return producto.cantProd! * producto.preProd!;
}

double ivaProducto(DataProductos producto) {
  final subT = producto.cantProd! * producto.preProd! * (1 - producto.desProd!);
  return subT * producto.ivaProd!;
}

double descuentoProducto(DataProductos producto) {
  return producto.cantProd! * producto.preProd! * producto.desProd!;
}

double subtotalProducto(DataProductos producto) {
  final subT = producto.cantProd! * producto.preProd! * (1 - producto.desProd!);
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

// Funcion para calcular el total neto (cantidad * precio)
double totalNeto(String factu) {
  var total = 0.0;

  for (final i in listaFactura) {
    if (i.numFact == factu) {
      for (final pro in i.products!) {
        total += pro.cantProd! * pro.preProd!;
      }
      break;
    }
  }
  return total;
}

// Calcular el iva
double ivaFactura(String factu) {
  var total = 0.0;

  for (final i in listaFactura) {
    if (i.numFact == factu) {
      for (final pro in i.products!) {
        final subT = pro.cantProd! * pro.preProd! * (1 - pro.desProd!);
        total += subT * pro.ivaProd!;
      }
      break;
    }
  }
  return total;
}

// calcular el descuentop de la factura
double descuFactura(String factu) {
  var total = 0.0;

  for (final i in listaFactura) {
    if (i.numFact == factu) {
      for (final pro in i.products!) {
        total += pro.cantProd! * pro.preProd! * pro.desProd!;
      }
      break;
    }
  }
  return total;
}

// funcion para calcular el total de la factura (precio de cantidad y el descuento)
double totalFactura(String factu) {
  var total = 0.0;

  for (final i in listaFactura) {
    if (i.numFact == factu) {
      for (final pro in i.products!) {
        final subT = pro.cantProd! * pro.preProd! * (1 - pro.desProd!);
        total += subT * (1 + pro.ivaProd!);
      }
      break;
    }
  }
  return total;
}

// Funcion para saber a quien aplicarle el descuento
double totalFacturaConCondicion(String factu) {
  var total = 0.0;

  for (final factura in listaFactura) {
    if (factura.numFact == factu) {
      final aplicarDescuento = !(factura.tipFact ?? true);

      for (final producto in factura.products ?? []) {
        var subtotal = (producto.preProd ?? 0) * (producto.cantProd ?? 0);

        if (aplicarDescuento) {
          subtotal -= subtotal * ((producto.desProd ?? 0) / 100);
        }

        total += subtotal * (1 + (producto.ivaProd ?? 0));
      }
    }
  }

  return total;
}


