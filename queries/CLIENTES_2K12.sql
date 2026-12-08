

select c.rif,
       c.cli_des as cliente,
	   v.cedula,
	   v.ven_des as vendedor,
          s.seg_des as canal,
	   t.des_tipo as lista_precio,
	   c.fax as ruta,
	   z.co_zon,
	   z.zon_des as estado
from saCliente c
left join saVendedor v on c.co_ven = v.co_ven
left join saSegmento s on c.co_seg = s.co_seg
left join saTipoCliente t on c.tip_cli = t.tip_cli
left join saZona z on c.co_zon = z.co_zon