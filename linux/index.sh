#!/usr/bin/env bash

# Express Project Aliases - Linux (Bash/Zsh)
#
# Add the following line to your ~/.bashrc (or ~/.zshrc):
#   . "$HOME/.config/alias/express-project-cli/linux/index.sh"
#
# Available commands:
#   new_express <name> | create_express <name> | new_express_project <name> | create_express_project <name>
#   express_database   | setup_express_database
#   express_auth       | setup_express_auth
#   express_mailer     | setup_express_mail
#   express_multer     | setup_express_multer
#   express_pdf        | setup_express_pdf

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"

. "$SCRIPT_DIR/create-new-project.sh"
. "$SCRIPT_DIR/setup-database.sh"
. "$SCRIPT_DIR/setup-auth.sh"
. "$SCRIPT_DIR/setup-mailer.sh"
. "$SCRIPT_DIR/setup-multer.sh"
. "$SCRIPT_DIR/setup-pdf.sh"

shopt -s expand_aliases 2>/dev/null || true

# Convenience aliases (mirroring the Windows naming style)
alias new-express=new_express
alias create-express=create_express
alias new-express-project=new_express_project
alias create-express-project=create_express_project
alias express-database=express_database
alias setup-express-database=setup_express_database
alias express-auth=express_auth
alias setup-express-auth=setup_express_auth
alias express-mailer=express_mailer
alias setup-express-mail=setup_express_mail
alias express-multer=express_multer
alias setup-express-multer=setup_express_multer
alias express-pdf=express_pdf
alias setup-express-pdf=setup_express_pdf
