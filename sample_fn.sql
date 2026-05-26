CREATE OR REPLACE FUNCTION public.fn_get_admin_profile(p_adminid character varying, p_orgid bigint, INOUT cur refcursor DEFAULT 'cur'::refcursor, INOUT sts integer DEFAULT 200, INOUT msg text DEFAULT 'Success'::text, INOUT "ErrMsg" text DEFAULT NULL::text)
 RETURNS record
 LANGUAGE plpgsql
AS $function$
/*
BEGIN;
SELECT * FROM fn_Get_Admin_Profile('B22601CFB91911EFBDA1000C2971ED6B',51);

FETCH ALL FROM cur;

COMMIT;

ROLLBACK;

SELECT * FROM UserDetail


*/

DECLARE
v_handler_invoked TEXT;
--p2 text;
BEGIN    
	
    
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_AdminID AND UserType = 2 LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_AdminID AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
						SELECT s.sts, s.msg into sts, msg FROM StatusMessage as s WHERE sm_id = 16;	

						OPEN cur FOR SELECT U.UserID AS Userid, O.OrgCode AS orgcode, U.UserImagePath AS profile_image FROM UserDetail U 
                        LEFT JOIN OrgDetail O ON O.OrgID = U.OrgID
                        WHERE U.UserID = P_AdminID AND U.OrgId = P_OrgID AND UserType = 2;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg into sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg into sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg into sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                SELECT s.sts, s.msg into sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Get_Admin_Profile', "ErrMsg");

                
                SELECT s.sts, s.msg, "ErrMsg" into sts, msg,"ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
                        
END;
$function$
;