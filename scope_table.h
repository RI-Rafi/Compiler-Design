#include "symbol_info.h"

class scope_table
{
private:
    int bucket_count;
    int unique_id;
    scope_table *parent_scope = NULL;
    vector<list<symbol_info *>> table;

    int hash_function(string name)
    {
      unsigned long long sum = 0;
        for (char ch : name)
        {
            sum += (unsigned char)ch;
        }
        return (int)(sum % bucket_count);
    }

public:
    scope_table(){
            this->bucket_count = 10;
            this->unique_id = 1;
            this->parent_scope = NULL;
            table.assign(bucket_count, list<symbol_info *>());
    }
    scope_table(int bucket_count, int unique_id, scope_table *parent_scope){
        this->bucket_count = bucket_count;
        this->unique_id = unique_id;
        this->parent_scope = parent_scope;
        table.assign(bucket_count, list<symbol_info *>());
    }
    scope_table *get_parent_scope(){
        return parent_scope;
    }
    int get_unique_id(){
        return unique_id;
    }
    symbol_info *lookup_in_scope(symbol_info* symbol){
        if (symbol==NULL)
        return NULL;
        return lookup_in_scope(symbol->get_name());
    }
    symbol_info *lookup_in_scope(string name){
    int bucket_no = hash_function(name);
    for (symbol_info *current_symbol : table[bucket_no])
    {
        if (current_symbol != NULL && current_symbol->get_name() ==name)
        {
            return current_symbol;
        }
    }
    return NULL;
}
    bool insert_in_scope(symbol_info* symbol){
        if (symbol == NULL)
        return false;

    if (lookup_in_scope(symbol) != NULL)
    {
        return false;
    }

    int bucket_no = hash_function(symbol->get_name());
    table[bucket_no].push_back(symbol);
    return true;
    }
    bool delete_from_scope(symbol_info* symbol){
    int bucket_no=hash_function(symbol->get_name());
    for (auto it =table[bucket_no].begin(); it != table[bucket_no].end(); ++it)
    { if ((*it) != NULL && (*it)->get_name() == symbol->get_name())
        {  delete *it;
            table[bucket_no].erase(it);
            return true;
        }
    }
    return false;
    }
    void print_scope_table(ofstream& outlog){
    outlog<<"ScopeTable #"<<unique_id<<endl;
    for (int i=0; i<bucket_count; i++)
    {if (table[i].empty())
        continue;
        outlog<<i<< " --> "<<endl;
        for (symbol_info *symbol : table[i])
        {outlog<<"< "<<symbol->get_name()<<" : "<<symbol->get_type()<<" >"<<endl<<endl;
            if (symbol->get_ID_type() == "Array")
            { outlog<<"Array"<<endl;
              outlog<<"Type: "<<symbol->get_var_type()<<endl;
              outlog<<"Size: "<<symbol->get_array_size()<<endl;
             outlog<<endl<<endl;}
            else if (symbol->get_ID_type() == "Function Definition" || symbol->get_ID_type() == "Function Declaration")
            {vector<string> parameter_types = symbol->get_parameter_types();
              vector<string> parameter_names = symbol->get_parameter_names();
               outlog<<symbol->get_ID_type()<<endl;
               outlog<<"Return Type: "<<symbol->get_var_type()<<endl;
               outlog<<"Number of Parameters: "<<parameter_types.size()<<endl;
               outlog<<"Parameter Details: ";
                for (size_t j = 0; j <parameter_types.size(); j++) {
                    if (j > 0)outlog<<", ";
                    outlog<<parameter_types[j];
                    if (j <parameter_names.size() && parameter_names[j]!="")
                    {outlog<<" "<<parameter_names[j]<<endl;}
                }outlog<<endl;}
            else
            { outlog<<"Variable"<<endl;
                outlog<<"Type: "<<symbol->get_var_type()<<endl;
                outlog<<endl;}
        }
    }
}
    ~scope_table(){
    for (int i = 0;i <bucket_count;i++)
    {for(symbol_info *symbol : table[i])
        {delete symbol;
        }table[i].clear();
    }table.clear();
    }

    // you can add more methods if you need
};
