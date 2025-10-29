quest auto_event begin
	state start begin

		-------------------------------------------------------------		
		-- Funções
		-------------------------------------------------------------
		function f_string()
			local colors = {
					warning = "|cFFFFFF00|h",
					success = "|cFF00FF00|h",
					danger = "|cFFFF0000|h",
					info = "|cFF00CCFF|h",
					reset = "|h|r"
				}
			return { colors = colors }
		end -- function

		function get_event_list()
			local eventos = {
			
				{ day = "Mon 21:30",
				  flag = "insignia",
				  name = "Guerra das Insígnias",
				  msg = "A Guerra das Insígnias irá começar em breve!" },

				{ day = "Tue 21:30",
				  flag = "invasao",
				  name = "Invasão de Monstros",
				  msg = "A Invasão de Monstros irá começar em breve!" },
				 
				 
				{ day = "Wed 21:30",
				  flag = "encruzilhada",
				  name = "Guerra da Encruzilhada",
				  msg = "A Guerra da Encruzilhada irá começar em breve!" },
				  
				{ day = "Thu 16:00",
				  flag = "invasao",
				  name = "Invasão de Monstros",
				  msg = "A Invasão de Monstros irá começar em breve!" },
				 
				{ day = "Fri 21:30",
				  flag = "insignia",
				  name = "Guerra das Insígnias",
				  msg = "A Guerra das Insígnias irá começar em breve!" },
				  
				{ day = "Sat 16:00",
				  flag = "invasao",
				  name = "Invasão de Monstros",
				  msg = "A Invasão de Monstros irá começar em breve!" },
				  
				{ day = "Sun 21:30",
				  flag = "tresimperios",
				  name = "Guerra dos Três Impérios",
				  msg = "A Guerra dos Três Impérios irá começar em breve!" },

				}
			-- Dias da semana: Mon=Segunda, Tue=Terca, Wed=Quarta, Thu=Quinta, Fri=Sexta, Sat=Sabado, Sun=Domingo
			
			return eventos
		end -- function

		function show_next_events()
			local fs = auto_event.f_string()
			say_title("Proximos Eventos")
			say("")
			say_reward("Eventos programados para hoje:")
			say("")
			
			local eventos = auto_event.get_event_list()
			local hoje = os.date("%a")
			local found = false
			
			for i, evento in ipairs(eventos) do
				if string.find(evento.day, hoje) then
					say(fs.colors.info .. evento.name .. fs.colors.reset)
					say(fs.colors.warning .. "        Horario: " .. string.sub(evento.day, 5) .. fs.colors.reset)
					say("")
					found = true
				end -- if
			end -- for
			
			if not found then
				say("Nenhum evento programado para hoje.")
			end -- if
			
			say("")
			wait()
		end -- function

		function event_enable()
			local fs = auto_event.f_string()
			game.set_event_flag("evento_auto", 1)
			syschat(fs.colors.success .. "[Evento Automático] - Você ativou os eventos automáticos!" .. fs.colors.reset)
			
			server_loop_timer("auto_event_timer", 60)
		end -- function
		
		function event_disable()
			local fs = auto_event.f_string()
			game.set_event_flag("evento_auto", 0)
			syschat(fs.colors.danger .. "[Evento Automático] - Você desativou os eventos automáticos!" .. fs.colors.reset)
		
			clear_server_timer("auto_event_timer")
		end -- funcion
		
		function is_active()
			return game.get_event_flag("evento_auto") > 0
		end -- function

		-------------------------------------------------------------
		-- Ativação
		-------------------------------------------------------------
		when letter with pc.is_gm() begin
			send_letter("Eventos Automáticos")
		end -- when
		when button or info begin
			local fs = auto_event.f_string()
			say_title("Painel Eventos Automáticos")
			say("")
			if auto_event.is_active() then
				say_reward("Status: " .. fs.colors.success .. "ATIVADO" .. fs.colors.reset)
			else
				say_reward("Status: " .. fs.colors.danger .. "DESATIVADO" .. fs.colors.reset)
			end -- if
			
			say("")
			say("O que deseja fazer?")
			say("")
			
			local opcoes = {}
			local ativo = auto_event.is_active()
			if ativo then
				table.insert(opcoes, "Desativar Sistema")
			else
				table.insert(opcoes, "Ativar Sistema")
			end -- if
			
			table.insert(opcoes, "Ver Proximos Eventos")
			table.insert(opcoes, "Fechar")
			
			local escolha = select_table(opcoes)
			
			if escolha == 1 then
				if auto_event.is_active() then
					say_title("Painel Eventos Automáticos")
					say("")
					say("Tem certeza que deseja DESATIVAR")
					say("o sistema de eventos automáticos?")
					say("")
					local confirm = select("Desativar", "Cancelar")
					if confirm == 1 then
						auto_event.event_disable()
					end -- if
				else
					say_title("Painel Eventos Automáticos")
					say("")
					say("Tem certeza que deseja ATIVAR")
					say("o sistema de eventos automáticos?")
					say("")
					local confirm = select("Ativar", "Cancelar")
					if confirm == 1 then
						auto_event.event_enable()
					end -- if
				end -- if
				
			elseif escolha == 2 then
				auto_event.show_next_events()
			end -- if
			
			if escolha < 3 then
				send_letter("Eventos Automáticos")
			end -- if
		end -- when
		
		-------------------------------------------------------------
		-- Configurações
		-------------------------------------------------------------
		when auto_event_timer.server_timer begin
			local now = os.date("%a %H:%M")
			local thirty_min = os.date("%a %H:%M", get_global_time() + 1800)
			local fifteen_min = os.date("%a %H:%M", get_global_time() + 900) 
			local one_min = os.date("%a %H:%M", get_global_time() + 60)
			local eventos = auto_event.get_event_list()

		-------------------------------------------------------------
		-- Avisos
		-------------------------------------------------------------
			for i, e in ipairs(eventos) do
				local tag = "[Sistema] "
				if e.day == thirty_min then
					if game.get_event_flag(e.flag .. "thirty_min") != 1 then
						notice_all(tag.."Faltam 30 minutos para "..e.name.."começar!")
						game.set_event_flag(e.flag .. "thirty_min", 1)
					end -- if
				end -- if

				if e.day == fifteen_min then
					if game.get_event_flag(e.flag .. "fifteen_min") != 1 then
						notice_all(tag.."Faltam 15 minutos para "..e.name.."começar!")
						game.set_event_flag(e.flag .. "fifteen_min", 1)
					end -- if
				end -- if
				
				if e.day == one_min then
					if game.get_event_flag(e.flag .. "one_min") != 1 then
						notice_all(tag.."Falta 1 minuto para "..e.name.."começar!")
						game.set_event_flag(e.flag .. "one_min", 1)
					end -- if
				end -- if
		-------------------------------------------------------------
		-- Inicio
		-------------------------------------------------------------
				if e.day == now then
					if game.get_event_flag(e.flag) != 1 then
						if e.flag == "insignia" then
							notice_all(tag..e.msg)
							notice_all(tag..e.name.." começou!")
							war_insignias.start_insignias(90, 120, 30)
							game.set_event_flag(e.flag, 0)
						elseif e.flag == "invasao" then
							notice_all(tag..e.msg)
							notice_all(tag..e.name.." começou!")
							event_city_invasion.start_full_invasion()
							game.set_event_flag(e.flag, 0)
						elseif e.flag == "encruzilhada" then
							notice_all(tag..e.msg)
							notice_all(tag..e.name.." começou!")
							forked_road.start_event_automatic()
							game.set_event_flag(e.flag, 0)
						elseif e.flag == "tresimperios" then
							notice_all(tag..e.msg)
							notice_all(tag..e.name.." começou!")
							kingdomswar.start_event_automatic()
							game.set_event_flag(e.flag, 0)
						end -- if
						
						game.set_event_flag(e.flag .. "thirty_min", 0)
						game.set_event_flag(e.flag .. "fifteen_min", 0)
						game.set_event_flag(e.flag .. "one_min", 0)
					end -- if
				end -- if
			end -- for
		end -- when
	end -- state
end -- quest

