local Teste

Teste = vape.Categories.Combat:CreateModule({
	Name = 'Teste',
	Function = function(callback)
		if callback then
			vape:CreateNotification('Teste', 'Módulo de teste ativado.', 3)
		end
	end,
	Tooltip = 'Módulo de teste; não altera a partida.'
})
