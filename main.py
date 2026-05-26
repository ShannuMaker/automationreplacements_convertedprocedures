import psycopg2
from test import dedupe_refcursor_params

def process_all_functions(
    host,
    port,
    dbname,
    user,
    password,
    replacements=None,
    schema=None
):
    """
    Fetch all PostgreSQL functions, apply replacements, and recreate them.

    :param replacements: dict {old: new}
    :param schema: optional schema filter
    """

    conn = None
    cur = None

    try:
        conn = psycopg2.connect(
            host=host,
            port=port,
            dbname=dbname,
            user=user,
            password=password
        )
        conn.autocommit = False
        cur = conn.cursor()

        # 1. Fetch all functions
        query = """
        SELECT
            n.nspname AS schema_name,
            p.proname AS function_name,
            pg_get_functiondef(p.oid) AS definition
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE p.prokind in ('f','p') and n.nspname='public' and p.proname like 'fn_%'
        order by function_name
        """

        #if schema:
        #    query += " AND n.nspname = %s"
        #    cur.execute(query, (schema,))
        #else:
        cur.execute(query)

        functions = cur.fetchall()

        print(f"Found {len(functions)} functions")

        # 2. Process each function
        for schema_name, function_name, definition in functions:
            try:
                print(f"\nProcessing: {schema_name}.{function_name}")

                

                modified_def = definition
                #print(dedupe_refcursor_params(modified_def))
                modified_def,i = dedupe_refcursor_params(modified_def)
                #print(modified_def)

                # 3. Apply replacements
                if replacements:
                    for old, new in replacements.items():
                        modified_def = modified_def.replace(old, new)

                # Skip if no change
                if modified_def == definition:
                    print("No changes, skipping")
                    continue

                # 4. Drop existing function safely (optional but recommended)
                drop_query = f"""
                DROP FUNCTION IF EXISTS {schema_name}.{function_name} CASCADE;
                """

                # ⚠️ NOTE: This drops ALL overloads — improve if needed
                #cur.execute(drop_query)

                # 5. Recreate function
                try:
                    #cur.execute(modified_def)
                    result.append(modified_def+';')
                    #print(modified_def)
                    
                except:
                    result.append(modified_def+';')
                    conn.rollback()
                    continue

                print("Updated successfully")

            except Exception as e:
                conn.rollback()
                print(f"Error in {schema_name}.{function_name}: {e}")
                continue

        conn.commit()
        print("\nAll done.")

    except Exception as e:
        print("Fatal error:", e)

    finally:
        if cur:
            cur.close()
        if conn:
            conn.close()


# ---------------- CLI ENTRY ----------------
if __name__ == "__main__":
    replacements = {
        #"o_sts": "sts",
        #"o_msg": "msg",
        #"o_error":"ErrMsg"# example
        #"cur refcursor":"cur refcursor DEFAULT 'cur'",
        #"cur2 refcursor":"cur2 refcursor DEFAULT 'cur2'",
        #"cur3 refcursor":"cur3 refcursor DEFAULT 'cur3'",
        #"cur4 refcursor":"cur4 refcursor DEFAULT 'cur4'",
        #"cur5 refcursor":"cur5 refcursor DEFAULT 'cur5'",
        #"cur6 refcursor":"cur6 refcursor DEFAULT 'cur6'",
        #"cur7 refcursor":"cur7 refcursor DEFAULT 'cur7'",
        #"cur8 refcursor":"cur8 refcursor DEFAULT 'cur8'",
        #"cur9 refcursor":"cur9 refcursor DEFAULT 'cur9'",
        #"cur10 refcursor":"cur10 refcursor DEFAULT 'cur10'",
        "StatusMessage":"StatusMessage as s",
        #"sts, msg":"s.sts, s.msg INTO sts, msg",
        "sts, msg":"s.sts, s.msg",
        "o_sts": "sts",
        "o_msg": "msg",
        'o_error':'"ErrMsg"'# example
        #"o_sts, o_msg":"sts, msg",
        #"OPEN cur FOR ":"",
        #"INOUT cur refcursor DEFAULT 'cur'::refcursor":"""INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null""",
        #'p2':'"ErrMsg"'
        
    }

    result = []

    process_all_functions(
        host="192.168.0.135",
        port=5432,
        dbname="DV_Dev",
        user="DeepVision",
        password="E0I200h@B02f",
        replacements=replacements,
        schema='public'   # or "public"
    )

    with open("get_fn.sql", "w", encoding="utf-8") as f:
        f.write("\n\n".join(result))
