local M = {}

function M.setup()
	local home = os.getenv("HOME")
	local jdtls_base = home .. "/.local/share/nvim/mason/packages/jdtls"
	local workspace_path = home .. "/.local/share/eclipse/" .. vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
	local config_path = jdtls_base .. "/config_linux"
	local launcher_path = vim.fn.glob(jdtls_base .. "/plugins/org.eclipse.equinox.launcher_*.jar")

	-- jdtls >= 1.63 (Eclipse 2026-09 platform) needs Java 25+ to run;
	-- projects can still target older runtimes below.
	local java_bin = "java"
	for _, candidate in ipairs({
		"/usr/lib/jvm/java-25-openjdk/bin/java",
		"/usr/lib/jvm/java-27-openjdk/bin/java",
		"/usr/lib/jvm/java-21-openjdk/bin/java",
	}) do
		if vim.fn.executable(candidate) == 1 then
			java_bin = candidate
			break
		end
	end

	-- Create workspace directory
	vim.fn.mkdir(workspace_path, "p")

	local config = {
		cmd = {
			java_bin,
			"-Declipse.application=org.eclipse.jdt.ls.core.id1",
			"-Dosgi.bundles.defaultStartLevel=4",
			"-Declipse.product=org.eclipse.jdt.ls.core.product",
			"-Dlog.level=WARNING",
			"-Xmx2g",
			"--add-modules=ALL-SYSTEM",
			"--add-opens",
			"java.base/java.util=ALL-UNNAMED",
			"--add-opens",
			"java.base/java.lang=ALL-UNNAMED",
			"-jar",
			launcher_path,
			"-configuration",
			config_path,
			"-data",
			workspace_path,
		},

		filetypes = { "java" },

		root_dir = vim.fs.dirname(
			vim.fs.find(
				{
					".git",
					"mvnw",
					"gradlew",
					"pom.xml",
					"build.gradle",
					"build.gradle.kts",
					"settings.gradle",
					"settings.gradle.kts",
				},
				{ upward = true }
			)[1] or vim.fn.getcwd()
		),

		settings = {
			java = {
				configuration = {
					runtimes = {
						{
							name = "JavaSE-17",
							path = "/usr/lib/jvm/java-17-openjdk",
							default = true,
						},
					},
				},
				progressReports = {
					enabled = false,
				},
				notifications = {
					enabled = false,
				},
			},
		},

		init_options = {
			extendedClientCapabilities = {
				progressReportProvider = false,
				classFileContentsSupport = false,
				generateToStringPromptSupport = true,
				hashCodeEqualsPromptSupport = true,
				advancedOrganizeImportsSupport = true,
				advancedGenerateAccessorsSupport = true,
				generateConstructorsPromptSupport = true,
				generateDelegateMethodsPromptSupport = true,
				moveRefactoringSupport = true,
				overrideMethodsPromptSupport = true,
			},
		},

		-- nvim-jdtls still accepts on_attach — it calls it directly after start_or_attach.
		-- We piggyback on the shared lsp.on_attach logic and also enable inlay hints.
		-- The global LspAttach autocmd (autocmds.lua) handles keymaps for Java too,
		-- so here we only need what jdtls-specific setup requires.
		on_attach = function(client, bufnr)
			vim.defer_fn(function()
				vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
			end, 100)
		end,
	}

	require("jdtls").start_or_attach(config)
end

return M
