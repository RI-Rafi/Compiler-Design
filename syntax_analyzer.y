%{

#include "symbol_table.h"

#define YYSTYPE symbol_info*
extern FILE *yyin;
int yyparse(void);
int yylex(void);
extern YYSTYPE yylval;

symbol_table *symtbl;

int lines       = 1;
int error_count = 0;
const int bucket_count = 10;

ofstream outlog;
ofstream outerr;

string current_type = "";
vector<string> param_types;
vector<string> param_names;

void report_error(string msg)
{
    outerr<<"Error at line "<<lines<<": "<<msg<<endl;
    outlog<<"Error at line "<<lines<<": "<<msg<<endl;
    error_count++;
}
void report_warning(string msg)
{
    outerr<<"Warning at line "<<lines<<": "<<msg<<endl;
    outlog<<"Warning at line "<<lines<<": "<<msg<<endl;
    error_count++;
}
string arith_type(string t1, string t2)
{
    if (t1 == "float" || t2 == "float") return "float";
    return "int";
}

void yyerror(char *s)
{
    outlog<<"At line "<<lines<<" "<<s<<endl<<endl;
}

%}

%token IF ELSE FOR WHILE DO BREAK INT CHAR FLOAT DOUBLE VOID RETURN SWITCH CASE DEFAULT CONTINUE PRINTLN ADDOP MULOP INCOP DECOP RELOP ASSIGNOP LOGICOP NOT LPAREN RPAREN LCURL RCURL LTHIRD RTHIRD COMMA SEMICOLON CONST_INT CONST_FLOAT ID

%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

%%


start : program
    {
        outlog<<"At line no: "<<lines<<" start : program "<<endl<<endl;
        outlog<<"Symbol Table"<<endl<<endl;
        symtbl->print_all_scopes(outlog);
    }
    ;


program : program unit
    {
        outlog<<"At line no: "<<lines<<" program : program unit "<<endl<<endl;
        outlog<<$1->get_name() + "\n" + $2->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "\n" + $2->get_name(), "program");
    }
    | unit
    {
        outlog<<"At line no: "<<lines<<" program : unit "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "program");
    }
    ;


unit : var_declaration
    {
        outlog<<"At line no: "<<lines<<" unit : var_declaration "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "unit");
    }
    | func_definition
    {
        outlog<<"At line no: "<<lines<<" unit : func_definition "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "unit");
    }
    ;


func_definition : type_specifier ID LPAREN parameter_list RPAREN
    {
        symbol_info *func_sym = new symbol_info($2->get_name(), "ID");
        func_sym->set_ID_type("Function Definition");
        func_sym->set_var_type($1->get_name());
        func_sym->set_parameter_types(param_types);
        func_sym->set_parameter_names(param_names);
        bool inserted = symtbl->insert(func_sym);
        if (!inserted) {
            report_error("Redefinition of function '" + $2->get_name() + "'");
            delete func_sym;
        }
    } compound_statement
    {
        outlog<<"At line no: "<<lines
            <<" func_definition : type_specifier ID LPAREN parameter_list RPAREN compound_statement "
            <<endl<<endl;
        outlog<<$1->get_name()<<" "<<$2->get_name()
            <<"(" + $4->get_name() + ")\n"<<$7->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + " " + $2->get_name()
                             + "(" + $4->get_name() + ")\n" + $7->get_name(), "func_def");
        param_types.clear();
        param_names.clear();
    }
    | type_specifier ID LPAREN RPAREN
    {
        symbol_info *func_sym = new symbol_info($2->get_name(), "ID");
        func_sym->set_ID_type("Function Definition");
        func_sym->set_var_type($1->get_name());
        bool inserted = symtbl->insert(func_sym);
        if (!inserted) {
            report_error("Redefinition of function '" + $2->get_name() + "'");
            delete func_sym;
        }
    } compound_statement
    {
        outlog<<"At line no: "<<lines
            <<" func_definition : type_specifier ID LPAREN RPAREN compound_statement "
            <<endl<<endl;
        outlog<<$1->get_name()<<" "<<$2->get_name()
            <<"()\n"<<$6->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + " " + $2->get_name()
                             + "()\n" + $6->get_name(), "func_def");
        param_types.clear();
        param_names.clear();
    }
    ;


parameter_list : parameter_list COMMA type_specifier ID
    {
        outlog<<"At line no: "<<lines
            <<" parameter_list : parameter_list COMMA type_specifier ID "<<endl<<endl;
        outlog<<$1->get_name()<<","<<$3->get_name()<<" "<<$4->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "," + $3->get_name() + " " + $4->get_name(), "param_list");
        param_types.push_back($3->get_name());
        param_names.push_back($4->get_name());
    }
    | parameter_list COMMA type_specifier
    {
        outlog<<"At line no: "<<lines
            <<" parameter_list : parameter_list COMMA type_specifier "<<endl<<endl;
        outlog<<$1->get_name()<<","<<$3->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "," + $3->get_name(), "param_list");
        param_types.push_back($3->get_name());
        param_names.push_back("");
    }
    | type_specifier ID
    {
        outlog<<"At line no: "<<lines
            <<" parameter_list : type_specifier ID "<<endl<<endl;
        outlog<<$1->get_name()<<" "<<$2->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + " " + $2->get_name(), "param_list");
        param_types.push_back($1->get_name());
        param_names.push_back($2->get_name());
    }
    | type_specifier
    {
        outlog<<"At line no: "<<lines
            <<" parameter_list : type_specifier "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "param_list");
        param_types.push_back($1->get_name());
        param_names.push_back("");
    }
    ;


compound_statement : LCURL
    {
        symtbl->enter_scope();
        outlog<<"New ScopeTable with ID "<<symtbl->get_current_scope_id()
            <<" created"<<endl<<endl;
        for (size_t i = 0; i < param_types.size(); i++) {
            if (param_names[i] != "") {
                symbol_info *param = new symbol_info(param_names[i], "ID");
                param->set_ID_type("Variable");
                param->set_var_type(param_types[i]);
                symtbl->insert(param);
            }
        }
        param_types.clear();
        param_names.clear();
        $$ = nullptr;
    } statements RCURL
    {
        outlog<<"At line no: "<<lines
            <<" compound_statement : LCURL statements RCURL "<<endl<<endl;
        outlog<<"{\n" + $3->get_name() + "\n}"<<endl<<endl;
        $$ = new symbol_info("{\n" + $3->get_name() + "\n}", "comp_stmnt");
        symtbl->print_all_scopes(outlog);
        int removed_id = symtbl->get_current_scope_id();
        symtbl->exit_scope();
        outlog<<"Scopetable with ID "<<removed_id<<" removed"<<endl<<endl;
    }
    | LCURL
    {
        symtbl->enter_scope();
        outlog<<"New ScopeTable with ID "<<symtbl->get_current_scope_id()
            <<" created"<<endl<<endl;
        for (size_t i = 0; i < param_types.size(); i++) {
            if (param_names[i] != "") {
                symbol_info *param = new symbol_info(param_names[i], "ID");
                param->set_ID_type("Variable");
                param->set_var_type(param_types[i]);
                symtbl->insert(param);
            }
        }
        param_types.clear();
        param_names.clear();
        $$ = nullptr;
    } RCURL
    {
        outlog<<"At line no: "<<lines
            <<" compound_statement : LCURL RCURL "<<endl<<endl;
        outlog<<"{\n}"<<endl<<endl;
        $$ = new symbol_info("{\n}", "comp_stmnt");
        symtbl->print_all_scopes(outlog);
        int removed_id = symtbl->get_current_scope_id();
        symtbl->exit_scope();
        outlog<<"Scopetable with ID "<<removed_id<<" removed"<<endl<<endl;
    };
var_declaration : type_specifier declaration_list SEMICOLON
    {
        outlog<<"At line no: "<<lines
            <<" var_declaration : type_specifier declaration_list SEMICOLON "<<endl<<endl;
        outlog<<$1->get_name()<<" "<<$2->get_name()<<";"<<endl<<endl;
        $$ = new symbol_info($1->get_name() + " " + $2->get_name() + ";", "var_dec");

        string var_type      = $1->get_name();
        vector<string> dec_names  = $2->get_declaration_names();
        vector<int>    dec_sizes  = $2->get_declaration_array_sizes();

        for (size_t i = 0; i < dec_names.size(); i++) {
            symbol_info *sym = new symbol_info(dec_names[i], "ID");
            sym->set_var_type(var_type);
            if (dec_sizes[i] >= 0) {
                sym->set_ID_type("Array");
                sym->set_array_size(dec_sizes[i]);
            } else {
                sym->set_ID_type("Variable");
            }

            bool inserted = symtbl->insert(sym);
            if (!inserted) {
                report_error("Multiple declaration of '" + dec_names[i] + "' in same scope");
                delete sym;
            }
        }
    };
type_specifier : INT
    {
        outlog<<"At line no: "<<lines<<" type_specifier : INT "<<endl<<endl;
        outlog<<"int"<<endl<<endl;
        $$ = new symbol_info("int", "type");
        current_type = "int";
    }
    | FLOAT
    {
        outlog<<"At line no: "<<lines<<" type_specifier : FLOAT "<<endl<<endl;
        outlog<<"float"<<endl<<endl;
        $$ = new symbol_info("float", "type");
        current_type = "float";
    }
    | VOID {
        outlog<<"At line no: "<<lines<<" type_specifier : VOID "<<endl<<endl;
        outlog<<"void"<<endl<<endl;
        $$ = new symbol_info("void", "type");
        current_type = "void";};


declaration_list : declaration_list COMMA ID
    {
        outlog<<"At line no: "<<lines
            <<" declaration_list : declaration_list COMMA ID "<<endl<<endl;
        outlog<<$1->get_name() + ","<<$3->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "," + $3->get_name(), "dec_list");
        vector<string> prev_names = $1->get_declaration_names();
        vector<int>    prev_sizes = $1->get_declaration_array_sizes();
        $$->set_declaration_names(prev_names);
        $$->set_declaration_array_sizes(prev_sizes);
        $$->add_declaration($3->get_name(), -1);
    }
    | declaration_list COMMA ID LTHIRD CONST_INT RTHIRD
    {
        outlog<<"At line no: "<<lines
            <<" declaration_list : declaration_list COMMA ID LTHIRD CONST_INT RTHIRD "
            <<endl<<endl;
        outlog<<$1->get_name() + ","<<$3->get_name()
            <<"["<<$5->get_name()<<"]"<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "," + $3->get_name()
                             + "[" + $5->get_name() + "]", "dec_list");
        vector<string> prev_names = $1->get_declaration_names();
        vector<int>    prev_sizes = $1->get_declaration_array_sizes();
        $$->set_declaration_names(prev_names);
        $$->set_declaration_array_sizes(prev_sizes);
        $$->add_declaration($3->get_name(), stoi($5->get_name()));
    }
    | ID
    {
        outlog<<"At line no: "<<lines
            <<" declaration_list : ID "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "dec_list");
        $$->add_declaration($1->get_name(), -1);
    }
    | ID LTHIRD CONST_INT RTHIRD
    {
        outlog<<"At line no: "<<lines
            <<" declaration_list : ID LTHIRD CONST_INT RTHIRD "<<endl<<endl;
        outlog<<$1->get_name()<<"["<<$3->get_name()<<"]"<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "[" + $3->get_name() + "]", "dec_list");
        $$->add_declaration($1->get_name(), stoi($3->get_name()));
    };


statements : statement
    {
        outlog<<"At line no: "<<lines<<" statements : statement "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "stmnts");
    }
    | statements statement
    {
        outlog<<"At line no: "<<lines<<" statements : statements statement "<<endl<<endl;
        outlog<<$1->get_name()<<"\n"<<$2->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "\n" + $2->get_name(), "stmnts");
    };


statement : var_declaration
    {
        outlog<<"At line no: "<<lines<<" statement : var_declaration "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "stmnt");
    }
    | func_definition{
        outlog<<"At line no: "<<lines<<" statement : func_definition "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "stmnt");
    }
    | expression_statement {
        outlog<<"At line no: "<<lines<<" statement : expression_statement "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "stmnt");
    }
    | compound_statement
    {
        outlog<<"At line no: "<<lines<<" statement : compound_statement "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "stmnt");
    }
    | FOR LPAREN expression_statement expression_statement expression RPAREN statement
    {
        outlog<<"At line no: "<<lines
            <<" statement : FOR LPAREN expression_statement expression_statement expression RPAREN statement "
            <<endl<<endl;
        outlog<<"for("<<$3->get_name()<<$4->get_name()
            <<$5->get_name()<<")\n"<<$7->get_name()<<endl<<endl;
        $$ = new symbol_info("for(" + $3->get_name() + $4->get_name()
                             + $5->get_name() + ")\n" + $7->get_name(), "stmnt");
    }
    | IF LPAREN expression RPAREN statement %prec LOWER_THAN_ELSE
    {
        outlog<<"At line no: "<<lines
            <<" statement : IF LPAREN expression RPAREN statement "<<endl<<endl;
        outlog<<"if("<<$3->get_name()<<")\n"<<$5->get_name()<<endl<<endl;
        $$ = new symbol_info("if(" + $3->get_name() + ")\n" + $5->get_name(), "stmnt");
    }
    | IF LPAREN expression RPAREN statement ELSE statement
    {
        outlog<<"At line no: "<<lines
            <<" statement : IF LPAREN expression RPAREN statement ELSE statement "<<endl<<endl;
        outlog<<"if("<<$3->get_name()<<")\n"<<$5->get_name()
            <<"\nelse\n"<<$7->get_name()<<endl<<endl;
        $$ = new symbol_info("if(" + $3->get_name() + ")\n" + $5->get_name()
                             + "\nelse\n" + $7->get_name(), "stmnt");
    }
    | WHILE LPAREN expression RPAREN statement
    {
        outlog<<"At line no: "<<lines
            <<" statement : WHILE LPAREN expression RPAREN statement "<<endl<<endl;
        outlog<<"while("<<$3->get_name()<<")\n"<<$5->get_name()<<endl<<endl;
        $$ = new symbol_info("while(" + $3->get_name() + ")\n" + $5->get_name(), "stmnt");
    }
    | PRINTLN LPAREN ID RPAREN SEMICOLON
    {
        outlog<<"At line no: "<<lines
            <<" statement : PRINTLN LPAREN ID RPAREN SEMICOLON "<<endl<<endl;
        outlog<<"printf("<<$3->get_name()<<");"<<endl<<endl;
        $$ = new symbol_info("printf(" + $3->get_name() + ");", "stmnt");
    }
    | RETURN expression SEMICOLON
    {
        outlog<<"At line no: "<<lines
            <<" statement : RETURN expression SEMICOLON "<<endl<<endl;
        outlog<<"return "<<$2->get_name()<<";"<<endl<<endl;
        $$ = new symbol_info("return " + $2->get_name() + ";", "stmnt");
    };


expression_statement : SEMICOLON
    {
        outlog<<"At line no: "<<lines
            <<" expression_statement : SEMICOLON "<<endl<<endl;
        outlog<<";"<<endl<<endl;
        $$ = new symbol_info(";", "expr_stmt");
    }
    | expression SEMICOLON
    {
        outlog<<"At line no: "<<lines
            <<" expression_statement : expression SEMICOLON "<<endl<<endl;
        outlog<<$1->get_name()<<";"<<endl<<endl;
        $$ = new symbol_info($1->get_name() + ";", "expr_stmt");
    };

variable : ID
    {
        outlog<<"At line no: "<<lines<<" variable : ID "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;

        $$ = new symbol_info($1->get_name(), "varbl");
        symbol_info *sym = symtbl->lookup($1->get_name());
        if (sym == NULL) {
            report_error("Undeclared variable '" + $1->get_name() + "'");
            $$->set_var_type("int");  
        } else {
            $$->set_var_type(sym->get_var_type());
            $$->set_ID_type(sym->get_ID_type());
            if (sym->get_ID_type() == "Array") {
                report_error("'" + $1->get_name()
                             + "' is an array; index required");
            }
        }
    }
    | ID LTHIRD expression RTHIRD
    {
        outlog<<"At line no: "<<lines
            <<" variable : ID LTHIRD expression RTHIRD "<<endl<<endl;
        outlog<<$1->get_name()<<"["<<$3->get_name()<<"]"<<endl<<endl;

        $$ = new symbol_info($1->get_name() + "[" + $3->get_name() + "]", "varbl");

        symbol_info *sym = symtbl->lookup($1->get_name());
        if (sym == NULL) {
            report_error("Undeclared variable '" + $1->get_name() + "'");
            $$->set_var_type("int");
        } else {
            $$->set_var_type(sym->get_var_type());
            if (sym->get_ID_type() != "Array") {
                report_error("'" + $1->get_name()
                             + "' is not an array; index cannot be used");
            }
            if ($3->get_var_type() != "int" && $3->get_var_type() != "") {
                report_error("Array index must be of integer type");
            }
        }
    };


expression : logic_expression
    {
        outlog<<"At line no: "<<lines
            <<" expression : logic_expression "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "expr");
        $$->set_var_type($1->get_var_type());
    }
    | variable ASSIGNOP logic_expression
    {
        outlog<<"At line no: "<<lines
            <<" expression : variable ASSIGNOP logic_expression "<<endl<<endl;
        outlog<<$1->get_name()<<"="<<$3->get_name()<<endl<<endl;

        $$ = new symbol_info($1->get_name() + "=" + $3->get_name(), "expr");

        string ltype = $1->get_var_type();  
        string rtype = $3->get_var_type();
        if (ltype != "" && rtype != "" && rtype != "void") {
            if (ltype == "int" && rtype == "float") {
                report_warning("Possible loss of data: float assigned to int variable '"
                               + $1->get_name() + "'");
            } else if (ltype == "void") {
                report_error("Assignment to void type variable '" + $1->get_name() + "'");
            } else if (ltype != rtype
                       && !(ltype == "float" && rtype == "int")) {
                report_error("Type mismatch in assignment to '" + $1->get_name()
                             + "': cannot assign " + rtype + " to " + ltype);
            }
        }
        $$->set_var_type(ltype);
    } ;


logic_expression : rel_expression
    {
        outlog<<"At line no: "<<lines
            <<" logic_expression : rel_expression "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "lgc_expr");
        $$->set_var_type($1->get_var_type());
    }
    | rel_expression LOGICOP rel_expression
    {
        outlog<<"At line no: "<<lines
            <<" logic_expression : rel_expression LOGICOP rel_expression "
            <<endl<<endl;
        outlog<<$1->get_name()<<$2->get_name()<<$3->get_name()<<endl<<endl;
        if ($1->get_var_type() == "void")
            report_error("Void expression used as operand of '" + $2->get_name() + "'");
        if ($3->get_var_type() == "void")
            report_error("Void expression used as operand of '" + $2->get_name() + "'");

        $$ = new symbol_info($1->get_name() + $2->get_name() + $3->get_name(), "lgc_expr");
        $$->set_var_type("int");
    };


rel_expression : simple_expression
    {
        outlog<<"At line no: "<<lines
            <<" rel_expression : simple_expression "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "rel_expr");
        $$->set_var_type($1->get_var_type());
    }
    | simple_expression RELOP simple_expression
    {
        outlog<<"At line no: "<<lines
            <<" rel_expression : simple_expression RELOP simple_expression "
            <<endl<<endl;
        outlog<<$1->get_name()<<$2->get_name()<<$3->get_name()<<endl<<endl;
        if ($1->get_var_type() == "void")
            report_error("Void expression used as operand of '" + $2->get_name() + "'");
        if ($3->get_var_type() == "void")
            report_error("Void expression used as operand of '" + $2->get_name() + "'");

        $$ = new symbol_info($1->get_name() + $2->get_name() + $3->get_name(), "rel_expr");
        $$->set_var_type("int");
    } ;


simple_expression : term
    {
        outlog<<"At line no: "<<lines
            <<" simple_expression : term "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "simp_expr");
        $$->set_var_type($1->get_var_type());
    }
    | simple_expression ADDOP term
    {
        outlog<<"At line no: "<<lines
            <<" simple_expression : simple_expression ADDOP term "<<endl<<endl;
        outlog<<$1->get_name()<<$2->get_name()<<$3->get_name()<<endl<<endl;
        if ($1->get_var_type() == "void")
            report_error("Void expression used as operand of '" + $2->get_name() + "'");
        if ($3->get_var_type() == "void")
            report_error("Void expression used as operand of '" + $2->get_name() + "'");

        $$ = new symbol_info($1->get_name() + $2->get_name() + $3->get_name(), "simp_expr");
        $$->set_var_type(arith_type($1->get_var_type(), $3->get_var_type()));
    } ;


term : unary_expression
    {
        outlog<<"At line no: "<<lines<<" term : unary_expression "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "term");
        $$->set_var_type($1->get_var_type());
    }
    | term MULOP unary_expression
    {
        outlog<<"At line no: "<<lines
            <<" term : term MULOP unary_expression "<<endl<<endl;
        outlog<<$1->get_name()<<$2->get_name()<<$3->get_name()<<endl<<endl;

        string op    = $2->get_name();
        string ltype = $1->get_var_type();
        string rtype = $3->get_var_type();
        if (ltype == "void")
            report_error("Void expression used as operand of '" + op + "'");
        if (rtype == "void")
            report_error("Void expression used as operand of '" + op + "'");
        if (op == "%") {
            if (ltype != "int")
                report_error("Left operand of '%' must be an integer");
            if (rtype != "int")
                report_error("Right operand of '%' must be an integer");
        }
        if ((op == "/" || op == "%") && $3->get_name() == "0")
            report_error("Division or modulus by zero");

        $$ = new symbol_info($1->get_name() + op + $3->get_name(), "term");
        if (op == "%")
            $$->set_var_type("int");
        else
            $$->set_var_type(arith_type(ltype, rtype));
    };


unary_expression : ADDOP unary_expression
    {
        outlog<<"At line no: "<<lines
            <<" unary_expression : ADDOP unary_expression "<<endl<<endl;
        outlog<<$1->get_name()<<$2->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name() + $2->get_name(), "un_expr");
        $$->set_var_type($2->get_var_type());
    }
    | NOT unary_expression
    {
        outlog<<"At line no: "<<lines
            <<" unary_expression : NOT unary_expression "<<endl<<endl;
        outlog<<"!"<<$2->get_name()<<endl<<endl;
        $$ = new symbol_info("!" + $2->get_name(), "un_expr");
        $$->set_var_type("int");
    }
    | factor
    {
        outlog<<"At line no: "<<lines
            <<" unary_expression : factor "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "un_expr");
        $$->set_var_type($1->get_var_type());
    } ;


factor : variable
    {
        outlog<<"At line no: "<<lines<<" factor : variable "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "fctr");
        $$->set_var_type($1->get_var_type());
    }
    | ID LPAREN argument_list RPAREN
    {
        outlog<<"At line no: "<<lines
            <<" factor : ID LPAREN argument_list RPAREN "<<endl<<endl;
        outlog<<$1->get_name()<<"("<<$3->get_name()<<")"<<endl<<endl;

        $$ = new symbol_info($1->get_name() + "(" + $3->get_name() + ")", "fctr");

        symbol_info *func = symtbl->lookup($1->get_name());
        if (func == NULL) {
            report_error("Undeclared function '" + $1->get_name() + "'");
            $$->set_var_type("int");
        } else if (func->get_ID_type() != "Function Definition" &&
                   func->get_ID_type() != "Function Declaration") {
            report_error("'" + $1->get_name() + "' is not a function");
            $$->set_var_type("int");
        } else {
            string ret_type = func->get_var_type();
            $$->set_var_type(ret_type);
            vector<string> def_params  = func->get_parameter_types();
            vector<string> call_args   = $3->get_parameter_types();

            if (def_params.size() != call_args.size()) {
                report_error("Function '" + $1->get_name()
                             + "': argument count mismatch (expected "
                             + to_string(def_params.size()) + ", got "
                             + to_string(call_args.size()) + ")");
            } else {
                for (size_t i = 0; i < def_params.size(); i++) {
                    string pt = def_params[i];
                    string at = call_args[i];
                    bool compatible = (pt == at) ||
                                      (pt == "float" && at == "int");
                    if (!compatible) {
                        report_error("Function '" + $1->get_name()
                                     + "': argument " + to_string(i + 1)
                                     + " type mismatch (expected " + pt
                                     + ", got " + at + ")");
                    }
                }
            }
        }
    }
    | LPAREN expression RPAREN
    {
        outlog<<"At line no: "<<lines
            <<" factor : LPAREN expression RPAREN "<<endl<<endl;
        outlog<<"("<<$2->get_name()<<")"<<endl<<endl;
        $$ = new symbol_info("(" + $2->get_name() + ")", "fctr");
        $$->set_var_type($2->get_var_type());
    }
    | CONST_INT
    {
        outlog<<"At line no: "<<lines<<" factor : CONST_INT "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "fctr");
        $$->set_var_type("int");
    }
    | CONST_FLOAT
    {
        outlog<<"At line no: "<<lines<<" factor : CONST_FLOAT "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "fctr");
        $$->set_var_type("float");
    }
    | variable INCOP
    {
        outlog<<"At line no: "<<lines<<" factor : variable INCOP "<<endl<<endl;
        outlog<<$1->get_name()<<"++"<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "++", "fctr");
        $$->set_var_type($1->get_var_type());
    }
    | variable DECOP
    {
        outlog<<"At line no: "<<lines<<" factor : variable DECOP "<<endl<<endl;
        outlog<<$1->get_name()<<"--"<<endl<<endl;
        $$ = new symbol_info($1->get_name() + "--", "fctr");
        $$->set_var_type($1->get_var_type());
    }
    ;

argument_list : arguments
    {
        outlog<<"At line no: "<<lines
            <<" argument_list : arguments "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;
        $$ = new symbol_info($1->get_name(), "arg_list");
        $$->set_parameter_types($1->get_parameter_types());
    }
    |
    {
        outlog<<"At line no: "<<lines
            <<" argument_list :  "<<endl<<endl;
        outlog<<""<<endl<<endl;
        $$ = new symbol_info("", "arg_list");
    }
    ;

arguments : arguments COMMA logic_expression
    {
        outlog<<"At line no: "<<lines
            <<" arguments : arguments COMMA logic_expression "<<endl<<endl;
        outlog<<$1->get_name()<<","<<$3->get_name()<<endl<<endl;

        $$ = new symbol_info($1->get_name() + "," + $3->get_name(), "arg");
        vector<string> prev = $1->get_parameter_types();
        prev.push_back($3->get_var_type());
        $$->set_parameter_types(prev);
    }
    | logic_expression
    {
        outlog<<"At line no: "<<lines
            <<" arguments : logic_expression "<<endl<<endl;
        outlog<<$1->get_name()<<endl<<endl;

        $$ = new symbol_info($1->get_name(), "arg");
        vector<string> types;
        types.push_back($1->get_var_type());
        $$->set_parameter_types(types);
    }
    ;

%%
int main(int argc, char *argv[])
{
    if (argc != 2) {
        cout<<"Please input file name"<<endl;
        return 0;
    }

    yyin = fopen(argv[1], "r");
    if (yyin == NULL) {
        cout<<"Couldn't open file"<<endl;
        return 0;
    }
    outlog.open("22201791_log.txt",   ios::trunc);
    outerr.open("22201791_error.txt", ios::trunc);
    symtbl = new symbol_table(bucket_count);
    outlog<<"New ScopeTable with ID "<<symtbl->get_current_scope_id()<<" created"<<endl<<endl;
    yyparse();

    outlog<<endl<<"Total lines: "<<lines<<endl;
    outlog<<"Total errors: "<<error_count<<endl;

    outerr<<"Total errors: "<<error_count<<endl;

    outlog.close();
    outerr.close();
    fclose(yyin);
    delete symtbl;
    return 0;
}