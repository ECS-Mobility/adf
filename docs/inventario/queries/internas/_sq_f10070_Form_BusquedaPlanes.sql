SELECT IIf(IsNull(Fechalimite),'Gris',IIf(DateDiff('d',Date(),Fechalimite)<0,'Rojo',IIf(DateDiff('d',Date(),Fechalimite)=0,'Amarillo','Verde'))) FROM [t_PlanesAccion] WHERE (Estado='En curso') 
