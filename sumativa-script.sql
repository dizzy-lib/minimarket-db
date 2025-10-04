-- Eliminar tablas en orden inverso respetando las dependencias de foreign keys
drop table detalle_venta cascade constraints;
drop table venta cascade constraints;
drop table vendedor cascade constraints;
drop table administrativo cascade constraints;
drop table empleado cascade constraints;
drop table producto cascade constraints;
drop table proveedor cascade constraints;
drop table categoria cascade constraints;
drop table marca cascade constraints;
drop table medio_pago cascade constraints;
drop table comuna cascade constraints;
drop table region cascade constraints;
drop table salud cascade constraints;
drop table afp cascade constraints;

-- Eliminar secuencias
drop sequence salud_seq;
drop sequence empleado_seq;

-- DML
create table region (
   id_region  number(4) not null,
   nom_region varchar2(255) not null,
   constraint region_pk primary key ( id_region )
);

create table comuna (
   id_comuna  number(4) not null,
   nom_comuna varchar2(100) not null,
   cod_region number(4) not null,
   constraint comuna_pk primary key ( id_comuna ),
   constraint comuna_fk_region foreign key ( cod_region )
      references region ( id_region )
);

create table proveedor (
   id_proveedor     number(5) not null,
   nombre_proveedor varchar2(150) not null,
   rut_proveedor    varchar2(10) not null,
   telefono         varchar2(10) not null,
   email            varchar2(200) not null,
   direccion        varchar2(200) not null,
   cod_comuna       number(4) not null,
   constraint proveedor_pk primary key ( id_proveedor ),
   constraint proveedor_fk_comuna foreign key ( cod_comuna )
      references comuna ( id_comuna )
);

create table marca (
   id_marca     number(3) not null,
   nombre_marca varchar2(25) not null,
   constraint marca_pk primary key ( id_marca )
);

create table categoria (
   id_categoria     number(3) not null,
   nombre_categoria varchar2(255) not null,
   constraint categoria_pk primary key ( id_categoria )
);

create table producto (
   id_producto     number(4) not null,
   nombre_producto varchar2(100) not null,
   precio_unitario number not null,
   origen_nacional char(1) not null,
   stock_minimo    number(3) not null,
   activo          char(1) not null,
   cod_marca       number(3) not null,
   cod_categoria   number(3) not null,
   cod_proveedor   number(5) not null,
   constraint producto_pk primary key ( id_producto ),
   constraint producto_fk_marca foreign key ( cod_marca )
      references marca ( id_marca ),
   constraint producto_fk_proveedor foreign key ( cod_proveedor )
      references categoria ( id_categoria )
);

create table medio_pago (
   id_mpago     number(3) not null,
   nombre_mpago varchar2(50) not null,
   constraint medio_pago_pk primary key ( id_mpago )
);

create table afp (
   id_afp  number(5)
      generated always as identity ( start with 210 increment by 6 )
   not null,
   nom_afp varchar2(255) not null,
   constraint afp_pk primary key ( id_afp )
);

create table salud (
   id_salud  number(4) not null,
   nom_salud varchar2(40) not null,
   constraint salud_pk primary key ( id_salud )
);

create table empleado (
   id_empleado        number(4) not null,
   rut_empleado       varchar2(10) not null,
   nombre_empleado    varchar2(25) not null,
   apellido_paterno   varchar(25) not null,
   apellido_materno   varchar2(25) not null,
   fecha_contratacion date not null,
   sueldo_base        number(10) not null,
   bono_jefatura      number(10),
   activo             char(1) not null,
   tipo_empleado      varchar2(25) not null,
   cod_empleado       number(4),
   cod_salud          number(4) not null,
   cod_afp            number(5) not null,
   constraint empleado_pk primary key ( id_empleado ),
   constraint empleado_fk_salud foreign key ( cod_salud )
      references salud ( id_salud ),
   constraint empleado_fk_afp foreign key ( cod_afp )
      references afp ( id_afp ),
   constraint empleado_fk_empleado foreign key ( cod_empleado )
      references empleado ( id_empleado )
);

create table venta (
   id_venta     number(4)
      generated always as identity ( start with 5050 increment by 3 )
   not null,
   fecha_venta  date not null,
   total_venta  number(10) not null,
   cod_mpago    number(3) not null,
   cod_empleado number(4) not null,
   constraint venta_pk primary key ( id_venta ),
   constraint venta_fk_empleado foreign key ( cod_empleado )
      references empleado ( id_empleado ),
   constraint venta_fk_medio_pago foreign key ( cod_mpago )
      references medio_pago ( id_mpago )
);

create table detalle_venta (
   cod_venta    number(4) not null,
   cod_producto number(4) not null,
   cantidad     number(6) not null,
   constraint detalle_venta_pk primary key ( cod_venta,
                                             cod_producto ),
   constraint det_venta_fk_venta foreign key ( cod_venta )
      references venta ( id_venta ),
   constraint det_venta_fk_producto foreign key ( cod_producto )
      references producto ( id_producto )
);

-- Tabla especializada: ADMINISTRATIVO
create table administrativo (
   id_empleado number(4) not null,
   constraint administrativo_pk primary key ( id_empleado ),
   constraint admin_fk_empleado foreign key ( id_empleado )
      references empleado ( id_empleado )
);

-- Tabla especializada: VENDEDOR
create table vendedor (
   id_empleado    number(4) not null,
   comision_venta number(5,2) not null,
   constraint vendedor_pk primary key ( id_empleado ),
   constraint vendedor_fk_empleado foreign key ( id_empleado )
      references empleado ( id_empleado )
);

-- Modificación de tablas con alter

-- El sueldo base de los empleados tiene que ser mayor o igual a 400.000
alter table empleado add constraint ck_sueldo_base check ( sueldo_base >= 400000 );

-- Los vendedores deben tener una comisión de venta entre 0 y 0.25
alter table vendedor
   add constraint ck_comision check ( comision_venta between 0 and 0.25 );

-- Los productos tienen que tener un stock mínimo de 3
alter table producto add constraint ck_venta_con_stock check ( stock_minimo >= 3 );

-- Los proveedores deben tener un email único
alter table proveedor add constraint un_email unique ( email );

-- Las marcas no pueden tener nombres duplicados
alter table marca add constraint un_nombre unique ( nombre_marca );

-- En el detalle de venta debe de existir al menos un producto
alter table detalle_venta add constraint ck_mas_un_producto check ( cantidad >= 1 );

-- creacion de secuencias para el poblamiento
create sequence salud_seq start with 2050 increment by 10 nocache nocycle;

create sequence empleado_seq start with 750 increment by 3 nocache nocycle;

-- poblacion de la bd
insert into salud (
   id_salud,
   nom_salud
) values ( salud_seq.nextval,
           'Fonasa' );

insert into salud (
   id_salud,
   nom_salud
) values ( salud_seq.nextval,
           'Isapre Colmena' );

insert into salud (
   id_salud,
   nom_salud
) values ( salud_seq.nextval,
           'Isapre Banmédica' );

insert into salud (
   id_salud,
   nom_salud
) values ( salud_seq.nextval,
           'Isapre Cruz Blanca' );

insert into afp ( nom_afp ) values ( 'AFP Hábitat' );

insert into afp ( nom_afp ) values ( 'Cuprum' );

insert into afp ( nom_afp ) values ( 'Provida' );

insert into afp ( nom_afp ) values ( 'PlanVital' );

insert into medio_pago (
   id_mpago,
   nombre_mpago
) values ( 11,
           'Efectivo' );

insert into medio_pago (
   id_mpago,
   nombre_mpago
) values ( 12,
           'Tarjeta Débito' );

insert into medio_pago (
   id_mpago,
   nombre_mpago
) values ( 13,
           'Tarjeta Crédito' );

insert into medio_pago (
   id_mpago,
   nombre_mpago
) values ( 14,
           'Cheque' );

insert into region (
   id_region,
   nom_region
) values ( 1,
           'Región Metropolitana' );

insert into region (
   id_region,
   nom_region
) values ( 2,
           'Valparaíso' );

insert into region (
   id_region,
   nom_region
) values ( 3,
           'BioBio' );

insert into region (
   id_region,
   nom_region
) values ( 4,
           'Los Lagos' );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( empleado_seq.nextval,
           '11111111-1',
           'Marcela',
           'Gonzáles',
           'Pérez',
           date '2022-03-15',
           950000,
           80000,
           'S',
           'Administrativo',
           null,
           2050,
           210 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 753,
           '22222222-2',
           'José',
           'Muñoz',
           'Ramírez',
           to_date('10-07-2021','DD-MM-YYYY'),
           900000,
           75000,
           'S',
           'Administrativo',
           null,
           2060,
           216 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 756,
           '33333333-3',
           'Verónica',
           'Soto',
           'Alarcón',
           to_date('05-01-2020','DD-MM-YYYY'),
           880000,
           70000,
           'S',
           'Vendedor',
           750,
           2060,
           228 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 759,
           '44444444-4',
           'Luis',
           'Reyes',
           'Fuentes',
           to_date('01-04-2023','DD-MM-YYYY'),
           560000,
           null,
           'S',
           'Vendedor',
           750,
           2070,
           228 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 762,
           '55555555-5',
           'Claudia',
           'Fernández',
           'Lagos',
           to_date('15-04-2023','DD-MM-YYYY'),
           600000,
           null,
           'S',
           'Vendedor',
           753,
           2070,
           216 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 765,
           '66666666-6',
           'Carlos',
           'Navarro',
           'Vega',
           to_date('01-05-2023','DD-MM-YYYY'),
           610000,
           null,
           'S',
           'Administrativo',
           753,
           2060,
           210 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 768,
           '77777777-7',
           'Javiera',
           'Pino',
           'Rojas',
           to_date('10-05-2023','DD-MM-YYYY'),
           650000,
           null,
           'S',
           'Administrativo',
           750,
           2050,
           210 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 771,
           '88888888-8',
           'Diego',
           'Mella',
           'Contreras',
           to_date('12-05-2023','DD-MM-YYYY'),
           620000,
           null,
           'S',
           'Vendedor',
           750,
           2060,
           216 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 774,
           '99999999-9',
           'Fernanda',
           'Salas',
           'Herrera',
           to_date('18-05-2023','DD-MM-YYYY'),
           570000,
           null,
           'S',
           'Vendedor',
           753,
           2070,
           228 );

insert into empleado (
   id_empleado,
   rut_empleado,
   nombre_empleado,
   apellido_paterno,
   apellido_materno,
   fecha_contratacion,
   sueldo_base,
   bono_jefatura,
   activo,
   tipo_empleado,
   cod_empleado,
   cod_salud,
   cod_afp
) values ( 777,
           '10101010-0',
           'Tomás',
           'Vidal',
           'Espinoza',
           to_date('01-06-2023','DD-MM-YYYY'),
           530000,
           null,
           'S',
           'Vendedor',
           null,
           2050,
           222 );

-- Insertar ventas
insert into venta (
   fecha_venta,
   total_venta,
   cod_mpago,
   cod_empleado
) values ( to_date('12-05-2023','DD-MM-YYYY'),
           225990,
           12,
           771 );

insert into venta (
   fecha_venta,
   total_venta,
   cod_mpago,
   cod_empleado
) values ( to_date('23-10-2023','DD-MM-YYYY'),
           524990,
           13,
           777 );

insert into venta (
   fecha_venta,
   total_venta,
   cod_mpago,
   cod_empleado
) values ( to_date('17-02-2023','DD-MM-YYYY'),
           466990,
           11,
           759 );

-- Hace el commit hacia la base de datos (aplica los cambios del poblamiento)
commit;

-- Informe 1
select id_empleado as identificador,
       nombre_empleado
       || ' '
       || apellido_paterno
       || ' '
       || apellido_materno as "NOMBRE COMPLETO",
       sueldo_base as salario,
       bono_jefatura as bonificacion,
       sueldo_base + bono_jefatura as "SALARIO SIMULADO"
  from empleado
 where activo = 'S'
   and bono_jefatura is not null
 order by sueldo_base + bono_jefatura desc,
          apellido_paterno desc;

-- Informe 2
select nombre_empleado
       || ' '
       || apellido_paterno
       || ' '
       || apellido_materno as empleado,
       sueldo_base as sueldo,
       sueldo_base * 0.08 as "POSIBLE AUMENTO",
       sueldo_base + ( sueldo_base * 0.08 ) as "SALARIO SIMULADO"
  from empleado
 where sueldo_base between 550000 and 800000
 order by sueldo_base asc;