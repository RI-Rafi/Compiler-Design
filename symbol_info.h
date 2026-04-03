#include<bits/stdc++.h>
using namespace std;

class symbol_info
{
private:
    string name;
    string type;
    // Write necessary attributes to store what type of symbol it is (variable/array/function)
    // Write necessary attributes to store the type/return type of the symbol (int/float/void/...)
    // Write necessary attributes to store the parameters of a function
    // Write necessary attributes to store the array size if the symbol is an array
    string ID_type;
    string var_type;
    vector<string> parameter_types;
    vector<string> parameter_names;
    int array_size;
    vector<string> declaration_names;
    vector<int> declaration_array_sizes;
public:
    symbol_info(string name, string type)
    {
        this->name = name;
        this->type = type;
        this->ID_type = "";
        this->var_type = "";
        this->array_size = -1;
    }
    string get_name()
    {
        return name;
    }
    string get_type()
    {
        return type;
    }
    void set_name(string name)
    {
        this->name = name;
    }
    void set_type(string type)
    {
        this->type = type;
    }
    // Write necessary functions to set and get the attributes
    string get_ID_type() 
    {
        return ID_type;
    }
    void set_ID_type(string ID_type)
    {
        this->ID_type = ID_type;
    }
    string get_var_type(){
        return var_type;
    }
    void set_var_type(string var_type)
    {
        this->var_type = var_type;
    }
    vector<string> get_parameter_types(){
         return parameter_types;
        }
    vector<string> get_parameter_names(){
        return parameter_names;
    }
    void set_parameter_types(const vector<string> &parameter_types)
    {this->parameter_types = parameter_types;
}
  void set_parameter_names(const vector<string> &parameter_names)
  {this->parameter_names = parameter_names;
    }
  void add_parameter(string parameter_type, string parameter_name = "")
    {parameter_types.push_back(parameter_type);
     parameter_names.push_back(parameter_name);
    }
    int get_array_size()
    {
        return array_size;
    }
    void set_array_size(int array_size){
        this->array_size = array_size;
    }
    vector<string> get_declaration_names()
    {
        return declaration_names;
    }
    vector<int> get_declaration_array_sizes(){
        return declaration_array_sizes;
    }
    void set_declaration_names(const vector<string> &declaration_names)
    {this->declaration_names = declaration_names;
    }
    void set_declaration_array_sizes(const vector<int> &declaration_array_sizes)
    {
        this->declaration_array_sizes = declaration_array_sizes;
    }
    void add_declaration(string declaration_name, int declaration_array_size = -1)
    {
        declaration_names.push_back(declaration_name);
        declaration_array_sizes.push_back(declaration_array_size);
    }
    ~symbol_info()
    {
        // Write necessary code to deallocate memory, if necessary
        parameter_types.clear();
        parameter_names.clear();
        declaration_names.clear();
        declaration_array_sizes.clear();
    }
};