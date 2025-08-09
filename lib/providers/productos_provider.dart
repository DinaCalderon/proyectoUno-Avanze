import 'package:facturas_base/models/fun_facturas.dart';
import 'package:flutter/material.dart';


class ProductosProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _productosTemp = [];

  void cargarProductos(List<DataProductos> productosOriginales) {
    _productosTemp = productosOriginales.map((producto) {
      return {
        'producto': producto,
        'cantidadTemporal': producto.cantProd ?? 0,
      };
    }).toList();
    notifyListeners();
  }

  List<Map<String, dynamic>> get productosTemp => _productosTemp;

  void aumentarCantidad(int index) {
    final cantidadMaxima = _productosTemp[index]['producto'].cantProd ?? 0;
    if (_productosTemp[index]['cantidadTemporal'] < cantidadMaxima) {
      _productosTemp[index]['cantidadTemporal']++;
      notifyListeners();
    }
  }

  void disminuirCantidad(int index) {
    if (_productosTemp[index]['cantidadTemporal'] > 0) {
      _productosTemp[index]['cantidadTemporal']--;
      notifyListeners();
    }
  }

  void editarCantidad(int index, int nuevaCantidad) {
    final cantidadMaxima = _productosTemp[index]['producto'].cantProd ?? 0;
    if (nuevaCantidad >= 0 && nuevaCantidad <= cantidadMaxima) {
      _productosTemp[index]['cantidadTemporal'] = nuevaCantidad;
      notifyListeners();
    }
  }
}
