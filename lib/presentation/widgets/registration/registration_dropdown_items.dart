import 'package:flutter/material.dart';

const kRegistrationDocTypeItems = [
  DropdownMenuItem(value: 'national_id', child: Text('Cédula de ciudadanía')),
  DropdownMenuItem(value: 'identity_card', child: Text('Tarjeta de identidad')),
  DropdownMenuItem(value: 'passport', child: Text('Pasaporte')),
  DropdownMenuItem(value: 'foreign_id', child: Text('Cédula de extranjería')),
];

const kRegistrationGenderItems = [
  DropdownMenuItem(value: 'male', child: Text('Masculino')),
  DropdownMenuItem(value: 'female', child: Text('Femenino')),
];

const kRegistrationMaritalItems = [
  DropdownMenuItem(value: 'single', child: Text('Soltero/a')),
  DropdownMenuItem(value: 'married', child: Text('Casado/a')),
  DropdownMenuItem(value: 'divorced', child: Text('Divorciado/a')),
  DropdownMenuItem(value: 'widowed', child: Text('Viudo/a')),
  DropdownMenuItem(value: 'free_union', child: Text('Unión libre')),
  DropdownMenuItem(value: 'separated', child: Text('Separado/a')),
];

const kRegistrationStatusItems = [
  DropdownMenuItem(value: 'active', child: Text('Activo')),
  DropdownMenuItem(value: 'inactive', child: Text('Inactivo')),
  DropdownMenuItem(value: 'transferred', child: Text('Trasladado')),
];
