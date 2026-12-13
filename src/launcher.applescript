-- Hermes Dashboard for macOS
-- Opens an SSH tunnel to the Raspberry Pi that runs Hermes, asks Hermes for a
-- one-use sign-in link and opens it in the default browser.
--
-- Settings live in ~/.config/hermes-dashboard.conf (PI_USER, PI_HOST, PORT).
-- They are asked on first launch; hold Option while opening the app to change them.
use AppleScript version "2.4"
use framework "AppKit"
use scripting additions

property appTitle : "Hermes Dashboard"
property confPath : ""

on confValue(key)
	return do shell script "sed -n 's/^" & key & "=//p' " & quoted form of confPath & " | head -1"
end confValue

on askText(prompt, defaultValue)
	repeat
		set answer to text returned of (display dialog prompt default answer defaultValue with title appTitle)
		if answer is not "" then return answer
	end repeat
end askText

-- Ask for the Pi's SSH user, address and dashboard port, and save them.
on askConfig()
	set curUser to "pi"
	set curHost to ""
	set curPort to "9119"
	if (do shell script "test -f " & quoted form of confPath & " && echo yes || echo no") is "yes" then
		if confValue("PI_USER") is not "" then set curUser to confValue("PI_USER")
		if confValue("PI_HOST") is not "" then set curHost to confValue("PI_HOST")
		if confValue("PORT") is not "" then set curPort to confValue("PORT")
	end if
	set piUser to askText("Usuário SSH do Raspberry Pi:", curUser)
	set piHost to askText("IP ou hostname do Raspberry Pi:", curHost)
	set dashPort to askText("Porta do dashboard do Hermes no Pi:", curPort)
	do shell script "mkdir -p ~/.config && printf 'PI_USER=%s\\nPI_HOST=%s\\nPORT=%s\\n' " & quoted form of piUser & " " & quoted form of piHost & " " & quoted form of dashPort & " > " & quoted form of confPath
end askConfig

on optionKeyDown()
	set flags to current application's NSEvent's modifierFlags() as integer
	set optionMask to current application's NSEventModifierFlagOption as integer
	return (flags div optionMask) mod 2 is 1
end optionKeyDown

on run
	set confPath to (POSIX path of (path to home folder)) & ".config/hermes-dashboard.conf"
	set hasConf to (do shell script "test -f " & quoted form of confPath & " && echo yes || echo no") is "yes"

	-- Settings from older versions kept user@host in one TARGET line.
	if hasConf and confValue("PI_HOST") is "" and confValue("TARGET") contains "@" then
		do shell script "t=$(sed -n 's/^TARGET=//p' " & quoted form of confPath & "); p=$(sed -n 's/^PORT=//p' " & quoted form of confPath & "); printf 'PI_USER=%s\\nPI_HOST=%s\\nPORT=%s\\n' \"${t%%@*}\" \"${t#*@}\" \"${p:-9119}\" > " & quoted form of confPath
	end if

	if (not hasConf) or optionKeyDown() then askConfig()

	set target to confValue("PI_USER") & "@" & confValue("PI_HOST")
	set dashPort to confValue("PORT")

	-- SSH tunnel: Mac 127.0.0.1:PORT -> Pi 127.0.0.1:PORT (the dashboard only listens on the Pi's loopback)
	set listening to do shell script "lsof -nP -iTCP:" & dashPort & " -sTCP:LISTEN >/dev/null 2>&1 && echo yes || echo no"
	if listening is "no" then
		try
			do shell script "ssh -f -N -o BatchMode=yes -o ConnectTimeout=8 -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -L " & dashPort & ":127.0.0.1:" & dashPort & " " & quoted form of target & " 2>&1"
		on error errMsg
			-- macOS blocks LAN access for apps without the Local Network permission:
			-- ssh then fails with "No route to host" even though the Pi is up.
			if errMsg contains "No route to host" then
				set lanMsg to "Não consegui alcançar " & target & " (" & errMsg & ")." & return & return & "Se o Pi está ligado, o macOS provavelmente está bloqueando o acesso à rede local deste app. Em Ajustes do Sistema → Privacidade e Segurança → Rede Local, ative \"Hermes Dashboard\" e abra o app de novo."
				set choice to button returned of (display dialog lanMsg buttons {"Trocar Pi", "Cancelar", "Abrir Ajustes"} default button 3 with icon caution with title appTitle)
				if choice is "Abrir Ajustes" then
					open location "x-apple.systempreferences:com.apple.preference.security?Privacy_LocalNetwork"
				else if choice is "Trocar Pi" then
					askConfig()
					run
				end if
				return
			end if
			set msg to "Não consegui conectar em " & target & "." & return & return & errMsg
			if errMsg contains "Permission denied" then
				set msg to msg & return & return & "Este Mac ainda não tem acesso por chave ao Pi. Clique em \"Configurar acesso\": o Terminal vai abrir e pedir a senha do Pi uma única vez."
			end if
			set choice to button returned of (display dialog msg buttons {"Trocar Pi", "Cancelar", "Configurar acesso"} default button 3 with icon caution with title appTitle)
			if choice is "Configurar acesso" then
				set cmd to "clear; echo '== Configurando acesso SSH ao Pi (" & target & ") =='; [ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519 -C macbook-hermes && ssh-copy-id -i ~/.ssh/id_ed25519.pub " & quoted form of target & " && echo && echo '✅ Pronto! Feche esta janela e abra o Hermes Dashboard de novo.'"
				tell application "Terminal"
					activate
					do script cmd
				end tell
			else if choice is "Trocar Pi" then
				askConfig()
				run
			end if
			return
		end try
	end if

	-- Ask Hermes on the Pi for a one-use sign-in link and open it right away
	display notification "Gerando link de acesso no Pi… leva uns 40 segundos." with title appTitle
	set scriptPath to POSIX path of (path to resource "get-link.sh")
	set res to do shell script "/bin/bash " & quoted form of scriptPath & " " & quoted form of target & " " & dashPort
	if res starts with "NOURL" then
		set choice to button returned of (display dialog "O Hermes não devolveu um link de login. Saída:" & return & return & res buttons {"Cancelar", "Abrir mesmo assim"} default button 2 with icon caution with title appTitle)
		if choice is "Abrir mesmo assim" then open location "http://127.0.0.1:" & dashPort
	else
		open location res
	end if
end run
