CREATE OR REPLACE PROCEDURE public.sp_update_reports_assetemphistory_generate(IN p_aehreport_uuid character varying, IN p_excelurl character varying, IN p_pdfurl character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	

	IF EXISTS(SELECT 'X' FROM AssetEmpHistoryReportGenerate WHERE AEHReport_UUID = P_AEHReport_UUID AND AssetType = 'VEHICLE' LIMIT 1) THEN
	BEGIN    
		IF (P_ExcelURL IS NOT NULL) THEN
		BEGIN
			UPDATE AssetEmpHistoryReportGenerate
			SET ExcelURL = P_ExcelURL
			WHERE AEHReport_UUID = P_AEHReport_UUID;
		END;
 		END IF;
       
		IF (P_PDFURL IS NOT NULL) THEN
		BEGIN
			UPDATE AssetEmpHistoryReportGenerate
			SET PDFURL = P_PDFURL
			WHERE AEHReport_UUID = P_AEHReport_UUID;
		END;
        END IF;
        
--		SQL_SAFE_UPDATES := 0;
		UPDATE AssetEmpHistoryReportGenerate
		SET 
		ReportStatus  	= P_ReportStatus,
		Updated 		= NOW(3)
		WHERE AEHReport_UUID = P_AEHReport_UUID;

		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
		
	END;
	ELSE 
	BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Update_Reports_AssetEmpHistory_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_update_reports_doc_generate(IN p_drgid_uuid character varying, IN p_excelurl character varying, IN p_pdfurl character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	

	IF EXISTS(SELECT 'X' FROM DocumentReportsGenerate WHERE DRGID_UUID = P_DRGID_UUID LIMIT 1) THEN
	BEGIN
--		SQL_SAFE_UPDATES := 0;
		UPDATE DocumentReportsGenerate
		SET 
		ReportStatus  	= P_ReportStatus,
		Updated 		= NOW()

		WHERE DRGID_UUID = P_DRGID_UUID;
    
		IF (P_ExcelURL IS NOT NULL) THEN
		BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE DocumentReportsGenerate
			SET ExcelURL 		= P_ExcelURL
			WHERE DRGID_UUID = P_DRGID_UUID;
		END;
 		END IF;
       
		IF (P_PDFURL IS NOT NULL) THEN
		BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE DocumentReportsGenerate
			SET PDFURL 			= P_PDFURL
			WHERE DRGID_UUID = P_DRGID_UUID;
		END;
        END IF;

		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
		
	END;
	ELSE 
	BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Update_Reports_Doc_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_update_reports_employee_sim_generate(IN p_reportid character varying, IN p_excelurl character varying, IN p_pdfurl character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	

	IF EXISTS(SELECT 'X' FROM EmployeeSimReportGenerate WHERE ESR_UUID = P_ReportID LIMIT 1) THEN
	BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE EmployeeSimReportGenerate
			SET 
			ExcelURL 		= P_ExcelURL,
			ReportStatus  	= P_ReportStatus,
			Updated 		= NOW()

			WHERE ESR_UUID = P_ReportID;
            
		IF (P_ExcelURL IS NOT NULL) THEN
		BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE EmployeeSimReportGenerate
			SET ExcelURL 		= P_ExcelURL
			WHERE ESR_UUID = P_ReportID;
		END;
		END IF;
        
		IF (P_PDFURL IS NOT NULL) THEN
		BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE EmployeeSimReportGenerate
			SET PDFURL 			= P_PDFURL
			WHERE ESR_UUID = P_ReportID;
		END;
		END IF;
        
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
		
	END;
	ELSE 
	BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Update_Reports_Employee_Sim_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_update_reports_employeeassets_generate(IN p_reportid character varying, IN p_excelurl character varying, IN p_pdfurl character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	
	IF EXISTS(SELECT 'X' FROM EmployeeAssetReport WHERE ReportID = P_ReportID LIMIT 1) THEN
	BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE EmployeeAssetReport
			SET 
			ExcelURL 		= P_ExcelURL,
			ReportStatus  	= P_ReportStatus,
			Updated 		= NOW()

			WHERE ReportID = P_ReportID;
            
		IF (P_ExcelURL IS NOT NULL) THEN
		BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE EmployeeAssetReport
			SET ExcelURL 		= P_ExcelURL
			WHERE ReportID = P_ReportID;
		END;
		END IF;
        
		IF (P_PDFURL IS NOT NULL) THEN
		BEGIN
--			SQL_SAFE_UPDATES := 0;
			UPDATE EmployeeAssetReport
			SET PDFURL 			= P_PDFURL
			WHERE ReportID = P_ReportID;
		END;
		END IF;
        
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
		
	END;
	ELSE 
	BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Update_Reports_EmployeeAssets_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_update_reports_simemphistory_generate(IN p_aehreport_uuid character varying, IN p_excelurl character varying, IN p_pdfurl character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	

	IF EXISTS(SELECT 'X' FROM AssetEmpHistoryReportGenerate WHERE AEHReport_UUID = P_AEHReport_UUID AND AssetType = 'SIM' LIMIT 1) THEN
	BEGIN    
		IF (P_ExcelURL IS NOT NULL) THEN
		BEGIN
			UPDATE AssetEmpHistoryReportGenerate
			SET ExcelURL = P_ExcelURL
			WHERE AEHReport_UUID = P_AEHReport_UUID;
		END;
 		END IF;
       
		IF (P_PDFURL IS NOT NULL) THEN
		BEGIN
			UPDATE AssetEmpHistoryReportGenerate
			SET PDFURL = P_PDFURL
			WHERE AEHReport_UUID = P_AEHReport_UUID;
		END;
        END IF;
        
--		SQL_SAFE_UPDATES := 0;
		UPDATE AssetEmpHistoryReportGenerate
		SET 
		ReportStatus  	= P_ReportStatus,
		Updated 		= NOW()
		WHERE AEHReport_UUID = P_AEHReport_UUID;

		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
		
	END;
	ELSE 
	BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Update_Reports_SimEmpHistory_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_update_user_password(IN p_loginuserid character varying, IN p_userpassword character varying, IN p_validtime integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT o_sts integer DEFAULT 200, INOUT o_msg text DEFAULT 'Success'::text, INOUT o_error text DEFAULT NULL::text)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_User_Fail_Count   SMALLINT;
    V_OTP_Fail_Count    SMALLINT;
    V_UD_ID             BIGINT;
    v_handler_invoked   TEXT; -- Declared but unused in the provided logic.
    "ErrMsg"                  TEXT; -- Declare "ErrMsg" for EXCEPTION block
BEGIN
    -- The main logic is wrapped in an inner BEGIN-END block to properly scope the EXCEPTION handler.
    -- The original EXCEPTION block was syntactically misplaced; it must follow a BEGIN keyword.
    BEGIN
        SELECT UD_ID INTO V_UD_ID FROM UserDetail WHERE UserID = P_LoginUserID LIMIT 1;

        IF (V_UD_ID IS NOT NULL) THEN -- Corrected condition from COALESCE(V_UD_ID,'')<>'' due to type mismatch
            BEGIN -- This BEGIN-END block existed in the original IF condition, so it's preserved.
                SELECT User_Fail_Count
                INTO V_User_Fail_Count
                FROM UserVerify
                WHERE UserID = P_LoginUserID
                  AND (EXTRACT(EPOCH FROM CURRENT_TIMESTAMP) - EXTRACT(EPOCH FROM COALESCE(User_Auth_Time, CURRENT_TIMESTAMP))) / 60 <= P_ValidTime -- MySQL TIMESTAMPDIFF converted
                ORDER BY UV_ID DESC
                LIMIT 1;

                SELECT OTP_Fail_Count
                INTO V_OTP_Fail_Count
                FROM OTPVerify
                WHERE UserID = P_LoginUserID
                  AND (EXTRACT(EPOCH FROM CURRENT_TIMESTAMP) - EXTRACT(EPOCH FROM COALESCE(OTP_Auth_Time, CURRENT_TIMESTAMP))) / 60 <= P_ValidTime -- MySQL TIMESTAMPDIFF converted
                ORDER BY OV_ID DESC
                LIMIT 1;

                IF (COALESCE(V_User_Fail_Count, 0) < 3) THEN
                    BEGIN -- This BEGIN-END block existed, so it's preserved.
                        IF(COALESCE(V_OTP_Fail_Count, 0) < 3) THEN
                            BEGIN -- This BEGIN-END block existed, so it's preserved.
                                UPDATE UserDetail
                                SET
                                    Userpassword           = P_Userpassword,
                                    IsDefaultPasscodeChanged = IsDefaultPasscodeChanged + 1,
                                    IsDefaultPasswordChanged = IsDefaultPasswordChanged + 1
                                WHERE UD_ID = V_UD_ID;

                                SELECT 200 AS sts, 'Password changed successfully' AS msg INTO o_sts, o_msg;
                            END;
                        ELSE
                            BEGIN -- This BEGIN-END block existed, so it's preserved.
                                SELECT 400 AS sts, 'Maximum OTP verify attempts reached' AS msg INTO o_sts, o_msg;
                            END;
                        END IF;
                    END; -- End of IF (COALESCE(V_User_Fail_Count, 0) < 3)
                ELSE
                    BEGIN -- This BEGIN-END block existed, so it's preserved.
                        SELECT 400 AS sts, 'Maximum login attempts reached' AS msg INTO o_sts, o_msg;
                    END;
                END IF;
            END; -- End of IF (V_UD_ID IS NOT NULL) inner block
        ELSE
            BEGIN -- This BEGIN-END block existed, so it's preserved.
                SELECT 400 AS sts, 'Invalid User' AS msg INTO o_sts, o_msg;
            END;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            -- Rule 10: Remove OPEN cursor for SELECT queries setting o_sts, o_msg.
            "ErrMsg" := 'No data found for UserID ' || COALESCE(P_LoginUserID, 'Unknown');
            SELECT s.sts, s.msg INTO sts, msg INTO o_sts, o_msg FROM StatusMessage as s WHERE sm_id = 11;
            o_error := "ErrMsg";

        WHEN OTHERS THEN
            -- Rule 10: Remove OPEN cursor for SELECT queries setting o_sts, o_msg.
            GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
            INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
            VALUES ('Update_User_Password', "ErrMsg");
            SELECT s.sts, s.msg INTO sts, msg INTO o_sts, o_msg FROM StatusMessage as s WHERE sm_id = 11;
            o_error := "ErrMsg";
    END; -- End of the main BEGIN-END block that includes the EXCEPTION handler
END;
$procedure$
;