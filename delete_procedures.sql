CREATE OR REPLACE PROCEDURE public.sp_delete_assetdetails(IN p_loginid character varying, IN p_orgid bigint, IN p_assetid character varying, INOUT sts integer DEFAULT 200, INOUT msg character varying DEFAULT 'Success'::text, INOUT ast_autoincr integer DEFAULT NULL::integer, INOUT "ErrMsg" text DEFAULT NULL::text)
 LANGUAGE plpgsql
AS $procedure$

/*
begin;
call sp_Delete_AssetDetails('B22601CFB91911EFBDA1000C2971ED6B',51,'3F9513CF0A2E11F0969F000C2971ED6B');

fetch all from c1;
commit;

rollback;


select * FROM AssetDetails WHERE  OrgID = 51

select * from  UserDetail
*/

        DECLARE
        V_OrgID         BIGINT;
    V_AD_ID             BIGINT;
        v_handler_invoked TEXT;
        "ErrMsg" text;

BEGIN



        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (COALESCE(V_OrgID, -1) <> -1) THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                IF EXISTS (SELECT 'X' FROM AssetDetails WHERE AssetID = P_AssetID AND OrgID = P_OrgID LIMIT 1) THEN
                                BEGIN
										SELECT AD_ID INTO V_AD_ID  FROM AssetDetails WHERE AssetID = P_AssetID AND OrgID = P_OrgID LIMIT 1;
--                                      SQL_SAFE_UPDATES := 0;
                    					DELETE FROM AssetDetails WHERE (AssetID,OrgID) = (select AssetID,OrgID from AssetDetails WHERE AssetID = P_AssetID AND OrgID = P_OrgID LIMIT 1) ;

                    					

                                        SELECT s.sts, s.msg,V_AD_ID  INTO s.sts, s.msg INTO sts, msg,  ast_autoincr FROM StatusMessage as s as s WHERE sm_id = 3;
                                END;
                                ELSE
                				BEGIN
                                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_id = 36;
                				END;
                                END IF;
            			END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 5;
        END;
        END IF;

        EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_AssetDetails', "ErrMsg");

                
                SELECT s.sts, s.msg  INTO s.sts, s.msg INTO sts, msg
                FROM StatusMessage as s as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_assign_asset_byempid(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, INOUT sts integer DEFAULT 200, INOUT msg character varying DEFAULT 'Success'::character varying, INOUT "ErrMsg" text DEFAULT NULL::text)
 LANGUAGE plpgsql
AS $procedure$
/*
BEGIN;

CALL sp_delete_assign_asset_byempid('B22601CFB91911EFBDA1000C2971ED6B',51,'TNL0284','c1');

FETCH ALL FROM c1;

COMMIT;


SELECT * FROM UserDetail

SELECT * FROM AssetDetails


*/


        DECLARE
        V_OrgID         BIGINT;
        V_AssetID       VARCHAR(50);
        v_handler_invoked TEXT;
        "ErrMsg" text;

BEGIN



        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (COALESCE(V_OrgID, -1) <> -1) THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN

                                        DROP  TABLE IF EXISTS TempAssetIDs;

                                        CREATE TEMP TABLE TempAssetIDs as
                                        SELECT EmpID, AssetID FROM AssetDetails WHERE EmpID = P_EmpID;

                                        DROP  TABLE IF EXISTS TempSimIDs;

                                        CREATE TEMP TABLE TempSimIDs as
                                        SELECT EmpID, SimID FROM SimDetails WHERE EmpID = P_EmpID;

--                    					SQL_SAFE_UPDATES := 0;
--                                      UPDATE AssetDetails A
--                                      JOIN TempAssetIDs JT ON A.AssetID = JT.AssetID
--                                      SET
--                                      EmpID                           = NULL,
--                                      AssignLocation  = NULL,
--                                      AssignDate              = NULL,
--                                      UsageType                       = NULL
--                    					WHERE A.OrgID = P_OrgId;

                                        UPDATE AssetDetails A
                                        SET
                                            EmpID = NULL,
                                            AssignLocation = NULL,
                                            AssignDate = NULL,
                                            UsageType = NULL
                                        FROM TempAssetIDs JT
                                        WHERE A.AssetID = JT.AssetID
                                        AND A.OrgID = P_OrgId;

--                    					SQL_SAFE_UPDATES := 0;
                                        UPDATE SimDetails S
                                        SET
                   	 					EmpID = NULL,
                                        AssignLocation  = NULL,
                                        AssignDate              = NULL
                                        FROM TempSimIDs JT WHERE S.SimID = JT.SimID
                    					AND S.OrgID = P_OrgId;

--                                      SQL_SAFE_UPDATES := 0;
                                        UPDATE EmployeeAsset_History EH
                                        SET
                                        UnAssignDate    = NOW(),
                                        Updated                 = NOW(),
                                        UpdatedBy       = P_LoginId
                                        FROM TempAssetIDs JT WHERE EH.AssetID = JT.AssetID
                    					AND EH.OrgID = P_OrgId;

--                                      SQL_SAFE_UPDATES := 0;
                                        UPDATE EmployeeAsset_History EH
                                        SET
                                        UnAssignDate    = NOW(),
                                        Updated                 = NOW(),
                                        UpdatedBy       = P_LoginId
                                        FROM TempSimIDs JT WHERE EH.AssetID = JT.SimID
                    					AND EH.OrgID = P_OrgId;

                                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_id = 91;
                                END;

                        		ELSE
            					BEGIN
                                 SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 19;
            					END;
            					END IF;
        END;
        ELSE
        BEGIN
                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 20;
        END;
        END IF;
   END;
   ELSE
   BEGIN
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 5;
   END;
   END IF;

   EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Assign_Asset_ByEmpID', "ErrMsg");

                
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg AS ErrMsg
                FROM StatusMessage as s as s
                WHERE sm_id = 11;





END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_assign_asset_datetime(IN p_loginid character varying, IN p_orgid bigint, IN p_vehicleid character varying, IN p_unassigndate character varying, IN p_unassigntime character varying, IN p_unassigncomments character varying, IN p_assetdamage character varying, IN p_damagedescription character varying, INOUT sts integer DEFAULT 200, INOUT msg character varying DEFAULT 'Success'::character varying, INOUT ad_id integer DEFAULT NULL::integer, INOUT emp_asset_id character varying DEFAULT NULL::character varying, INOUT "ErrMsg" text DEFAULT NULL::text)
 LANGUAGE plpgsql
AS $procedure$

/*call public.sp_delete_assign_asset_datetime('B22601CFB91911EFBDA1000C2971ED6B',51,'5FA59B3DC51011F09700000C2971ED6B',current_date::varchar,current_timestamp::varchar,'testing','','')
select * from AssetStatus_Logs
SELECT empid, * FROM AssetDetails where orgid =51;
ALTER SEQUENCE "assetstatus_logs_ASL_ID_seq" RESTART WITH 1000;
*/

        DECLARE
        V_OrgID                                 BIGINT;
        V_EAH_ID                                BIGINT;
        V_AD_ID                                 INT;
        V_EmpID                                 VARCHAR(50);
    V_EmpAsset_UUID                     VARCHAR(50);
        V_ASL_UUID                              VARCHAR(50);
        v_handler_invoked TEXT;
        

BEGIN



        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (COALESCE(V_OrgID, -1) <> -1) THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                SELECT EmpID, a.AD_ID INTO V_EmpID, V_AD_ID
                				FROM AssetDetails a WHERE AssetID = P_VehicleID AND OrgId = P_OrgId LIMIT 1;

                                SELECT EmpAsset_UUID INTO V_EmpAsset_UUID
                                FROM EmployeeAsset_History
                                WHERE AssetID = P_VehicleID AND OrgID = P_OrgID
                                ORDER BY Created DESC LIMIT 1;

                                IF(COALESCE(V_EmpID, '') <> '') THEN
                                BEGIN
                                        SELECT EAH_ID INTO V_EAH_ID
                                        FROM EmployeeAsset_History
                                        WHERE AssetID = P_VehicleID
                                        ORDER BY Created DESC LIMIT 1;

--                                      START TRANSACTION;
--                                      SQL_SAFE_UPDATES := 0;
                                        UPDATE AssetDetails
                                        SET
                                        EmpID                           = NULL,
                                        AssignLocation          = NULL,
                                        AssignDate                      = NULL,
                    					AssignTime                  = NULL,
                    					AssignComments              = NULL,
                                        UsageType                       = NULL,
                    					StatusCode                  = 'IDLE',
                    					StatusSubCode               = 'READY_TO_ASSIGN',
                                        StatusAssignDate        = CURRENT_DATE,
                    					LastUpdated                 = NOW(),
                                        UpdatedBy                       = P_LoginId
                                        WHERE AssetID = P_VehicleID;

                                        DELETE FROM AssetDocuments WHERE AssetID = P_VehicleID AND AssetFileType = 'ASSIGN_VEHICLE_DOCUMENTS';

                                        UPDATE EmployeeAsset_History
                                        SET
                                        UnAssignDate            = P_UnAssignDate::date,
                    					UnAssignTime                = P_UnAssignTime::timestamp,
                    					UnAssignComments    = P_UnAssignComments,
                    					AssetDamage                 = P_AssetDamage,
                   						DamageDescription   = P_DamageDescription,
                                        Updated                         = NOW(),
                                        UpdatedBy                       = P_LoginId
                                        WHERE EAH_ID = V_EAH_ID;

--                                        V_ASL_UUID := UPPER(REPLACE(UUID(), '-', ''));
										V_ASL_UUID :=  UPPER(REPLACE(gen_random_uuid()::text, '-', ''));										

                                        INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode, StatusAssignDate, OrgID, CreatedBy)
                                        VALUES
                                        (V_ASL_UUID, P_VehicleID, 'VEHICLE', 'IDLE', 'READY_TO_ASSIGN', CURRENT_DATE, P_OrgID, P_LoginID);

                                        SELECT s.sts, s.msg,V_AD_ID,V_EmpAsset_UUID INTO s.sts, s.msg INTO sts, msg,  ad_id , emp_asset_id FROM StatusMessage as s as s WHERE sm_id = 91;
--                    COMMIT;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 36;
                                END;
                                END IF;
            END;
            ELSE
            BEGIN
                                 SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 20;
        END;
        END IF;
   END;
   ELSE
   BEGIN
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg  FROM StatusMessage as s as s WHERE sm_Id = 5;
   END;
   END IF;


        EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Assign_Asset_DateTime', "ErrMsg");

                
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg AS ErrMsg
                FROM StatusMessage as s as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_assign_asset_sim(IN p_loginid character varying, IN p_orgid bigint, IN p_simid character varying, IN p_unassign_date character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID		BIGINT;
 	V_EmpID 	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    

    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				SELECT EmpID INTO V_EmpID  FROM SimDetails WHERE SimID = P_SimID AND OrgId = P_OrgId LIMIT 1;
                  
				IF(V_EmpID IS NOT NULL) THEN
				BEGIN
--					SQL_SAFE_UPDATES := 0;
					UPDATE SimDetails
					SET
					EmpID			= NULL,
					AssignDate 		= NULL
					WHERE SimID = P_SimID;
					
--					SQL_SAFE_UPDATES := 0;
					UPDATE EmployeeAsset_History
					SET
					UnAssignDate	= P_Unassign_Date,
					Updated 		= NOW(3),
					UpdatedBy 		= P_LoginId
					WHERE AssetID = P_SimID AND EmpID = V_EmpID;
					
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 91;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 43;
				END;
				END IF;
            END;
            ELSE 
            BEGIN 
				 SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE 
        BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
        END;
        END IF;
   END; 
   ELSE 
   BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Assign_Asset_Sim', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
    
    
	 
   
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_assign_asset_sim(IN p_loginid character varying, IN p_orgid bigint, IN p_simid character varying, IN p_unassign_date character varying, INOUT sts integer DEFAULT 200, INOUT msg character varying DEFAULT 'Success'::character varying, INOUT "ErrMsg" text DEFAULT NULL::text)
 LANGUAGE plpgsql
AS $procedure$


        DECLARE
        V_OrgID         BIGINT;
        V_EmpID         VARCHAR(50);
        v_handler_invoked TEXT;
        

BEGIN



        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (COALESCE(V_OrgID, -1) <> -1) THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                SELECT EmpID INTO V_EmpID  FROM SimDetails WHERE SimID = P_SimID AND OrgId = P_OrgId LIMIT 1;

                                IF(V_EmpID IS NOT NULL) THEN
                                BEGIN
--                                      SQL_SAFE_UPDATES := 0;
                                        UPDATE SimDetails
                                        SET
                                        EmpID                   = NULL,
                                        AssignDate              = NULL
                                        WHERE SimID = P_SimID;

--                                      SQL_SAFE_UPDATES := 0;
                                        UPDATE EmployeeAsset_History
                                        SET
                                        UnAssignDate    = P_Unassign_Date,
                                        Updated                 = NOW(),
                                        UpdatedBy               = P_LoginId
                                        WHERE AssetID = P_SimID AND EmpID = V_EmpID;

                                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_id = 91;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 43;
                                END;
                                END IF;
            END;
            ELSE
            BEGIN
                                 SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
                        SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 20;
        END;
        END IF;
   END;
   ELSE
   BEGIN
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_Id = 5;
   END;
   END IF;

        EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg FROM StatusMessage as s as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Assign_Asset_Sim', "ErrMsg");

                
                SELECT s.sts, s.msg INTO s.sts, s.msg INTO sts, msg
                FROM StatusMessage as s as s
                WHERE sm_id = 11;





END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_assign_asset_v1(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, IN p_assetid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    
	DECLARE 
	V_OrgID		BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	
    
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS (SELECT 'X' FROM AssetDetails WHERE AssetID = P_AssetID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN	
					IF EXISTS (SELECT 'X' FROM AssetDetails WHERE AssetID = P_AssetID AND EmpID = P_EmpID LIMIT 1) THEN
					BEGIN	
--						SQL_SAFE_UPDATES := 0;
						UPDATE AssetDetails
						SET
						EmpID			= NULL,
						AssignLocation 	= NULL,
						AssignDate 		= NULL, 
						UsageType		= NULL
						WHERE AssetID = P_AssetID;
						
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 91;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 36;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Assign_Asset_V1', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
   
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_assign_empclientinventory(IN p_loginid character varying, IN p_orgid bigint, IN p_clientinventory_uuid character varying, IN p_unassigndate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE V_OrgID		BIGINT;
 	V_EmpID 	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				SELECT EmpID INTO V_EmpID  FROM EmpClientInventory_History WHERE ClientInventory_UUID = P_ClientInventory_UUID AND OrgId = P_OrgId LIMIT 1;
                
				IF(V_EmpID IS NOT NULL) THEN
				BEGIN
--					SQL_SAFE_UPDATES := 0;
                    UPDATE EmpClientInventory_History
					SET
					UnAssignDate	= P_UnAssignDate,
					Updated 		= NOW(3),
					UpdatedBy 		= P_LoginId
					WHERE ClientInventory_UUID = P_ClientInventory_UUID AND OrgId = P_OrgId;
                    
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 93;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 87;
				END;
				END IF;
            END;
            ELSE 
            BEGIN 
				 SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE 
        BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
        END;
        END IF;
   END; 
   ELSE 
   BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Assign_EmpClientInventory', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
	 
   
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_clientdetail(IN p_loginid character varying, IN p_orgid bigint, IN p_client_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
 
	DECLARE 
	V_OrgID		BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM ClientDetail WHERE Client_UUID = P_Client_UUID LIMIT 1) THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM Employee WHERE Client_UUID = P_Client_UUID AND RowStatus = 'A' LIMIT 1) THEN
					BEGIN
--						SQL_SAFE_UPDATES := 0;				
						DELETE  FROM ClientDetail WHERE Client_UUID = P_Client_UUID;
						
						SELECT sts, CONCAT('Sub client ', Lower(msg)) AS msg FROM StatusMessage as s WHERE sm_id = 3;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 113;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 12;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_ClientDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_employee_additionaldocs(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_ad_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
/* 
begin;
call sp_delete_employee_additionaldocs('D9E9C05AE53711EFBA7E000C2971ED6B','2C6B6F819D9711EFAA0D000C2971ED6B',51::bigint,'','c1');
fetch all from c1;
commit;

rollback;

SELECT * FROM StatusMessage as s

select * FROM UserDetail
*/

DECLARE 
V_OrgID		BIGINT;
v_handler_invoked TEXT;
"ErrMsg" text;


BEGIN


    
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM Tmp_Employee WHERE EmpID = P_EmpID LIMIT 1) THEN
				BEGIN
					IF EXISTS(SELECT 'X' FROM Tmp_AdditionalDocuments WHERE EmpID = P_EmpID LIMIT 1) THEN 
					BEGIN
--						SQL_SAFE_UPDATES := 0;	
--						DELETE FROM Tmp_AdditionalDocuments 
--                        WHERE EmpID = P_EmpID AND AD_UUID = P_AD_UUID ORDER BY AD_ID DESC LIMIT 1;
						DELETE FROM Tmp_AdditionalDocuments
						WHERE AD_ID = (
						    SELECT AD_ID
						    FROM Tmp_AdditionalDocuments
						    WHERE EmpID = P_EmpID
						      AND AD_UUID = P_AD_UUID
						    ORDER BY AD_ID DESC
						    LIMIT 1
						);
						
						SELECT s.sts, s.msg INTO sts, msg, P_EmpID AS empid FROM StatusMessage as s WHERE sm_id = 3;
					END;
                    ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
					END;
					END IF;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Employee_AdditionalDocs', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_employeedetail(IN p_orgid bigint, IN p_loginid character varying, IN p_empid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
/*
begin;
CALL sp_Delete_EmployeeDetail(51,'B22601CFB91911EFBDA1000C2971ED6B','TNL0029','c1');

fetch all from c1;
commit;


rollback;

select * from userdetail;


SELECT * FROM employee WHERE  OrgID = 51 AND RowStatus = 'A'

*/

    DECLARE 
	V_UserType		INT;
 	V_EmailID		VARCHAR(50);
    V_Emp_UUID		VARCHAR(50);
    V_SessionID		VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    

    
	IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginID LIMIT 1) THEN
		BEGIN
			SELECT UserType INTO V_UserType FROM UserDetail WHERE OrgID = P_OrgID AND UserID = P_LoginID LIMIT 1;

            IF (V_UserType = 2) THEN
			BEGIN                
				SELECT Emp_UUID, SessionID, EmailID INTO V_Emp_UUID, V_SessionID, V_EmailID 
                FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1;
                
                IF (V_Emp_UUID IS NOT NULL) THEN
                BEGIN
--					START TRANSACTION;                    
--					SQL_SAFE_UPDATES := 0;              
                    IF EXISTS(SELECT 'X' FROM AssetDetails WHERE EmpID = P_EmpID LIMIT 1) THEN
                    BEGIN
--						SQL_SAFE_UPDATES := 0;
						UPDATE AssetDetails
						SET EmpID = NULL
						WHERE EmpID = P_EmpID;
                    END;
                    END IF;
                    
                    IF EXISTS(SELECT 'X' FROM SimDetails WHERE EmpID = P_EmpID LIMIT 1) THEN
                    BEGIN
--						SQL_SAFE_UPDATES := 0;
						UPDATE SimDetails
						SET EmpID = NULL
						WHERE EmpID = P_EmpID;
                    END;
                    END IF;
                    
					UPDATE Passport SET RowStatus = 'D' WHERE EmpID = P_EmpID;
					UPDATE Visa SET RowStatus = 'D' WHERE EmpID = P_EmpID;				
					UPDATE DrivingLicense SET RowStatus = 'D' WHERE EmpID = P_EmpID;
					UPDATE Emirates SET RowStatus = 'D' WHERE EmpID = P_EmpID;
					UPDATE Insurance SET RowStatus = 'D' WHERE EmpID = P_EmpID;
					UPDATE AdditionalDocuments SET RowStatus = 'D' WHERE EmpID = P_EmpID;
					UPDATE EmployeeAsset_History SET RowStatus = 'D' WHERE EmpID = P_EmpID;	
					UPDATE EmployeeStatus_Logs SET RowStatus = 'D' WHERE EmpID = P_EmpID;	
					UPDATE UserDetail SET RowStatus = 'D' WHERE UserName = V_EmailID;	
					UPDATE Employee SET RowStatus = 'D' WHERE EmpID = P_EmpID;	
--					COMMIT;
					
					SELECT s.sts, s.msg INTO sts, msg, P_EmpID AS empid, V_SessionID AS sessionid, V_EmailID AS mail FROM StatusMessage as s WHERE sm_id = 3;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 37;
				END;
				END IF;
			END;
			ELSE
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 26;
			END;
			END IF;
		END;
		ELSE
		BEGIN
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 5;
		END;
		END IF;
	END;
	ELSE
    BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;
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
                VALUES ('Delete_EmployeeDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
--        
                    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_orgdetail(IN p_userid character varying, IN p_orgid bigint, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
/*
begin;

call sp_delete_orgdetail('2C6B6F819D9711EFAA0D000C2971ED6B',0,'c1');

fetch all from c1;

commit;

SELECT * FROM UserDetail


*/

    DECLARE 
	V_OrgCode	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN


	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_UserID AND UserType = 1 LIMIT 1) THEN
    BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 22;
			END;
			ELSE
			BEGIN
--				START TRANSACTION;
--					SQL_SAFE_UPDATES := 0;
					
					DELETE FROM RoleFeatureMap WHERE OrgID = P_OrgID;
					
					DELETE FROM Roles WHERE OrgID = P_OrgID;
					
					DELETE FROM UserDetail WHERE OrgID = P_OrgID;
                    
                    SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID;
					
					DELETE FROM OrgDetail WHERE OrgID = P_OrgID;
                    
					SELECT s.sts, s.msg INTO sts, msg, P_OrgID AS orgid, V_OrgCode AS orgcode FROM StatusMessage as s WHERE sm_id = 3;
--				COMMIT;
			END;
			END IF;
		END;
		ELSE
		BEGIN
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;
		END;
		END IF;
	END;
    ELSE
    BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 5;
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
                VALUES ('Delete_OrgDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_pre_employee_details(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 		BIGINT;
    V_SessionID		VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN       
				SELECT SessionID INTO V_SessionID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
--					START TRANSACTION;
                    INSERT INTO Pre_VisaDetails_History(PVD_ID, Process_UUID, ProcessID, PassportNo, PassportName, Passport_IssueDate, 
                    Passport_ExpiryDate, Passport_DocPath, Passport_AddDocPath, DOB, Nationality, NationalIDPath, Passport_RawData, 
                    SponsorType, Address, Category, Visit_VisaPath, Agency_Spoc, Designation, PersonalPhotoPath, PakistanIDPath, 
                    HomeCountryDLPath, OfferLetterPath, LoanPaperPath, RTATestPath, Surname, MaritalStatus, Gender, DeductionAmount, 
                    Email, Personal_CountryCode, Personal_ContactNo, Emergency_CountryCode, Emergency_ContactNo, Emergency_ContactName, 
                    Emergency_ContactRelation, Emergency_CntOtherRelation, PrimaryClient_UUID, Client_UUID, ContactNo, MOHREStatus, 
                    PACTDate, MOLNo, MOLSTPath, MOLMBPath, MOL_IssueDate, MOL_ReceivedDate, MOLStatus, MOL_RawData, SignMOL_DocPath, 
                    SignMOLDate, EVisaPath, EVisa_FileNo, EVisa_IssueDate, EVisa_ReceivedDate, EVisa_ExpiryDate, EVisa_Profession, 
                    EVisa_RawData, ChangeStsPath, ChangeSts_IssueDate, ChangeSts_ApprovalDate, ChangeSts_ExpiryDate, ChangeSts_RawData, 
                    MedicalPath, Medical_RefNo, Medical_IssueDate, Medical_RawData, TawjeehPath, TawjeehDate, TawjeehLocation, 
                    EIDPath, EID_AppNumber, EID_AppLocation, EID_AppDate, EID_AppTime, EID_RawData, EIDStatus, PassportCustody, 
                    CustodyReason, CustodyDate, StampingPath, Stamping_IssueDate, Stamping_ExpiryDate, Stamping_RawData, OEIDNo, 
                    OEIDPath, OEID_IssueDate, OEID_ExpiryDate, OEID_RawData, OrgID, CreatedBy, Created, UpdatedBy, Updated, 
                    RowStatus, Stage_UUID, CurrentStage, SessionID, IsDLSkip, RejectedStage)
                    SELECT PVD_ID, Process_UUID, ProcessID, PassportNo, PassportName, Passport_IssueDate, 
                    Passport_ExpiryDate, Passport_DocPath, Passport_AddDocPath, DOB, Nationality, NationalIDPath, Passport_RawData, 
                    SponsorType, Address, Category, Visit_VisaPath, Agency_Spoc, Designation, PersonalPhotoPath, PakistanIDPath, 
                    HomeCountryDLPath, OfferLetterPath, LoanPaperPath, RTATestPath, Surname, MaritalStatus, Gender, DeductionAmount, 
                    Email, Personal_CountryCode, Personal_ContactNo, Emergency_CountryCode, Emergency_ContactNo, Emergency_ContactName, 
                    Emergency_ContactRelation, Emergency_CntOtherRelation, PrimaryClient_UUID, Client_UUID, ContactNo, MOHREStatus, 
                    PACTDate, MOLNo, MOLSTPath, MOLMBPath, MOL_IssueDate, MOL_ReceivedDate, MOLStatus, MOL_RawData, SignMOL_DocPath, 
                    SignMOLDate, EVisaPath, EVisa_FileNo, EVisa_IssueDate, EVisa_ReceivedDate, EVisa_ExpiryDate, EVisa_Profession, 
                    EVisa_RawData, ChangeStsPath, ChangeSts_IssueDate, ChangeSts_ApprovalDate, ChangeSts_ExpiryDate, ChangeSts_RawData, 
                    MedicalPath, Medical_RefNo, Medical_IssueDate, Medical_RawData, TawjeehPath, TawjeehDate, TawjeehLocation, 
                    EIDPath, EID_AppNumber, EID_AppLocation, EID_AppDate, EID_AppTime, EID_RawData, EIDStatus, PassportCustody, 
                    CustodyReason, CustodyDate, StampingPath, Stamping_IssueDate, Stamping_ExpiryDate, Stamping_RawData, OEIDNo, 
                    OEIDPath, OEID_IssueDate, OEID_ExpiryDate, OEID_RawData, OrgID, CreatedBy, Created, UpdatedBy, Updated, 
                    RowStatus, Stage_UUID, CurrentStage, SessionID, IsDLSkip, 0
                    FROM Pre_VisaDetails
                    WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID;
                    
                    INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
                    EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, EDI_SafetyKitIssueSts, 
                    EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, EDI_RoadAssessTestDate, EDI_RoadAssessTestStatus, 
                    EDI_RoadAssessReAttemptDate, EDI_RoadFinalTestDate, EDI_RoadFinalTestStatus, EDI_RoadFinalReAttemptDate, 
                    EDI_ODLReceivePath, EDI_ODL_Number, EDI_ODL_IssueDate, EDI_ODL_ExpiryDate, EDI_ODLTrafficCode, EDI_ODL_RawData, 
                    FND_EyeTestDate, FND_Designation, FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, 
                    FND_MOIPaymentDate, FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus, 
                    FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus, FND_YardReAttemptDate, 
                    FND_RoadAssessTestDate, FND_RoadAssessReAttemptDate, FND_RoadAssessTestStatus, FND_RoadFinalTestDate, 
                    FND_RoadFinalTestStatus, FND_RoadFinalReAttemptDate, FND_MOIFinalPaymentPath, FND_MOIFinalPaymentDate, 
                    FND_DLPath, FND_DL_Number, FND_DL_IssueDate, FND_DL_ExpiryDate, FND_DLTrafficCode, FND_DL_RawData, FND_ODL_ReceiveDate, 
                    ECO_FileOpenDate, ECO_MaterialReceiveSts, ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, 
                    ECO_TheoryTranslation, ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, 
                    ECO_RoadAssessTestDate, ECO_RoadAssessTestStatus, ECO_RoadAssessReAttemptDate, ECO_RoadFinalTestDate, 
                    ECO_RoadFinalTestStatus, ECO_RoadFinalReAttemptDate, ECO_ODLReceivePath, ECO_ODL_Number, ECO_ODL_IssueDate, 
                    ECO_ODL_ExpiryDate, ECO_ODLTrafficCode, ECO_ODL_RawData, DLExistLocationSts, DLExistImagePath, 
					DLExistName, DLExistNumber, DLExistIssueDate, DLExistExpiryDate, DLExistDOB, DLStatus, OrgID, CreatedBy, Created, 
                    UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, LeftStageID, RejectedStage)
                    SELECT PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
                    EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, EDI_SafetyKitIssueSts, 
                    EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, EDI_RoadAssessTestDate, EDI_RoadAssessTestStatus, 
                    EDI_RoadAssessReAttemptDate, EDI_RoadFinalTestDate, EDI_RoadFinalTestStatus, EDI_RoadFinalReAttemptDate, 
                    EDI_ODLReceivePath, EDI_ODL_Number, EDI_ODL_IssueDate, EDI_ODL_ExpiryDate, EDI_ODLTrafficCode, EDI_ODL_RawData, 
                    FND_EyeTestDate, FND_Designation, FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, 
                    FND_MOIPaymentDate, FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus, 
                    FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus, FND_YardReAttemptDate, 
                    FND_RoadAssessTestDate, FND_RoadAssessReAttemptDate, FND_RoadAssessTestStatus, FND_RoadFinalTestDate, 
                    FND_RoadFinalTestStatus, FND_RoadFinalReAttemptDate, FND_MOIFinalPaymentPath, FND_MOIFinalPaymentDate, 
                    FND_DLPath, FND_DL_Number, FND_DL_IssueDate, FND_DL_ExpiryDate, FND_DLTrafficCode, FND_DL_RawData, FND_ODL_ReceiveDate, 
                    ECO_FileOpenDate, ECO_MaterialReceiveSts, ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, 
                    ECO_TheoryTranslation, ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, 
                    ECO_RoadAssessTestDate, ECO_RoadAssessTestStatus, ECO_RoadAssessReAttemptDate, ECO_RoadFinalTestDate, 
                    ECO_RoadFinalTestStatus, ECO_RoadFinalReAttemptDate, ECO_ODLReceivePath, ECO_ODL_Number, ECO_ODL_IssueDate, 
                    ECO_ODL_ExpiryDate, ECO_ODLTrafficCode, ECO_ODL_RawData, DLExistLocationSts, DLExistImagePath, 
					DLExistName, DLExistNumber, DLExistIssueDate, DLExistExpiryDate, DLExistDOB, DLStatus, OrgID, 
                    CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, LeftStageID, 0
					FROM Pre_DrivingLicense
                    WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID;
                    
--					SQL_SAFE_UPDATES := 0;
					DELETE FROM  Pre_VisaDetails_Duration WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID;
 					DELETE FROM  Pre_LeftStageDetails WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID;
 					DELETE FROM  Pre_DrivingLicense WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID;
					DELETE FROM  Pre_VisaDetails WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID;

					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 3;
					COMMIT;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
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
                VALUES ('Delete_Pre_Employee_Details', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_primary_clientdetail(IN p_loginid character varying, IN p_orgid bigint, IN p_primaryclient_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
 
	DECLARE 
	V_OrgID		BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM PrimaryClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM ClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID AND OrgID = P_OrgID LIMIT 1) THEN
					BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Employee WHERE PrimaryClient_UUID = P_PrimaryClient_UUID AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
--							SQL_SAFE_UPDATES := 0;					
							DELETE FROM PrimaryClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID;
							
							SELECT sts, CONCAT('Primary client ', Lower(msg)) AS msg FROM StatusMessage as s WHERE sm_id = 3;
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 114;
						END;
						END IF;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 79;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 78;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Primary_ClientDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_assetemp_history_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_aehreport_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID		BIGINT;
 	V_ExcelURL	VARCHAR(100);
 	V_PdfURL	VARCHAR(100);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM AssetEmpHistoryReportGenerate WHERE AEHReport_UUID = P_AEHReport_UUID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN
					SELECT ExcelURL, PdfURL INTO V_ExcelURL, V_PdfURL 
                    FROM AssetEmpHistoryReportGenerate
					WHERE  AssetType = 'VEHICLE' AND AEHReport_UUID = P_AEHReport_UUID AND OrgID = P_OrgID;
                    
--					SQL_SAFE_UPDATES := 0;
					DELETE FROM AssetEmpHistoryReportGenerate
					WHERE AEHReport_UUID = P_AEHReport_UUID AND OrgID = P_OrgID;

					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;

                    SELECT V_ExcelURL AS excel, V_PdfURL AS pdf;

					END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
				END;
				END IF;
			END;
			
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_AssetEmp_History_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_assetemp_history_generate_json(IN p_aehreport_uuids json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	
	
--	IF EXISTS(SELECT 'X' FROM AssetEmpHistoryReportGenerate WHERE AEHReport_UUID IN (SELECT AEHReport_UUID 
--				FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS AEHReport_UUIDFROM (SELECT JSONB_PATH_QUERY(P_AEHReport_UUIDs::JSONB, "$[*]") json_data) t) jt1) LIMIT 1) THEN
--	BEGIN
--		SQL_SAFE_UPDATES := 0;
--		DELETE FROM AssetEmpHistoryReportGenerate
--		WHERE AssetType = 'VEHICLE' AND AEHReport_UUID IN 
--        (SELECT AEHReport_UUID FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS AEHReport_UUIDFROM (SELECT JSONB_PATH_QUERY(P_AEHReport_UUIDs::JSONB, "$[*]") json_data) t) jt1);
--
--		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
--	END;
--	ELSE 
--	BEGIN
--		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
--	END;
--	END IF;

	IF EXISTS (
    SELECT 1
    FROM AssetEmpHistoryReportGenerate
    WHERE AEHReport_UUID IN (
        SELECT jsonb_array_elements_text(P_AEHReport_UUIDs::jsonb)
    )
	) THEN

    DELETE FROM AssetEmpHistoryReportGenerate
    WHERE AssetType = 'VEHICLE'
    AND AEHReport_UUID IN (
        SELECT jsonb_array_elements_text(P_AEHReport_UUIDs::jsonb)
    );

    OPEN cur FOR
    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;

ELSE

    OPEN cur FOR
    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;

END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Reports_AssetEmp_History_Generate_JSON', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_doc_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_drgid_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID		BIGINT;
 	V_ExcelURL	VARCHAR(100);
 	V_PdfURL	VARCHAR(100);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM DocumentReportsGenerate WHERE DRGID_UUID = P_DRGID_UUID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN
					SELECT ExcelURL, PdfURL INTO V_ExcelURL, V_PdfURL 
                    FROM DocumentReportsGenerate
					WHERE DRGID_UUID = P_DRGID_UUID AND OrgID = P_OrgID;
                    
--					SQL_SAFE_UPDATES := 0;
					DELETE FROM DocumentReportsGenerate
					WHERE DRGID_UUID = P_DRGID_UUID AND OrgID = P_OrgID;

					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 97;
                    
                    OPEN cur2 FOR SELECT V_ExcelURL AS excel, V_PdfURL AS pdf;

					END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
				END;
				END IF;
			END;
			
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_Doc_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_doc_generate_json(IN p_drgid_uuids json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	
		
--	IF EXISTS(SELECT 'X' FROM DocumentReportsGenerate WHERE DRGID_UUID IN (SELECT DRGID_UUID 
--				FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS DRGID_UUIDFROM (SELECT JSONB_PATH_QUERY(P_DRGID_UUIDs::JSONB, "$[*]") json_data) t) jt1) LIMIT 1) THEN
--	BEGIN                    
--		SQL_SAFE_UPDATES := 0;
--		DELETE FROM DocumentReportsGenerate
--		WHERE DRGID_UUID IN 
--		(SELECT DRGID_UUID FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS DRGID_UUIDFROM (SELECT JSONB_PATH_QUERY(P_DRGID_UUIDs::JSONB, "$[*]") json_data) t) jt1);
--
--		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
--
--		END;
--	ELSE 
--	BEGIN
--		OPEN cur2 FOR SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
--	END;
--	END IF;



	IF EXISTS (
    SELECT 1
    FROM DocumentReportsGenerate
    WHERE DRGID_UUID IN (
        SELECT jsonb_array_elements_text(P_DRGID_UUIDs::jsonb)
    )
	) THEN

    DELETE FROM DocumentReportsGenerate
    WHERE  DRGID_UUID IN (
        SELECT jsonb_array_elements_text(P_DRGID_UUIDs::jsonb)
    );

	OPEN cur FOR
    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;

	ELSE 
	
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
	
	END IF;
    
	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Reports_Doc_Generate_JSON', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_doc_schedule(IN p_loginid character varying, IN p_orgid bigint, IN p_rsd_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    
	DECLARE 
	V_OrgID		BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM ReportsScheduleDetails WHERE RSD_UUID = P_RSD_UUID LIMIT 1) THEN
				BEGIN		
--					SQL_SAFE_UPDATES := 0;
					DELETE  FROM ReportsScheduleDetails WHERE RSD_UUID = (SELECT RSD_UUID FROM ReportsScheduleDetails WHERE  RSD_UUID = P_RSD_UUID LIMIT 1);
					
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_Doc_Schedule', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_employee_sim_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_reportid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID		BIGINT;
 	V_ExcelURL	VARCHAR(100);
 	V_PdfURL	VARCHAR(100);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM EmployeeSimReportGenerate WHERE ESR_UUID = P_ReportID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN
					SELECT ExcelURL, PdfURL INTO V_ExcelURL, V_PdfURL 
                    FROM EmployeeSimReportGenerate
					WHERE ESR_UUID = P_ReportID AND OrgID = P_OrgID;
                    
--                    START TRANSACTION;
--					SQL_SAFE_UPDATES := 0;                    
                    DELETE FROM EmployeeSimReportGenMapping WHERE ESR_UUID = P_ReportID AND OrgID = P_OrgID;
					DELETE FROM EmployeeSimReportGenerate WHERE ESR_UUID = P_ReportID AND OrgID = P_OrgID;
--					COMMIT;
                    
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;

                    OPEN cur2 FOR SELECT V_ExcelURL AS excel, V_PdfURL AS pdf;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 39;
				END;
				END IF;
			END;
			
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_Employee_Sim_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_employee_sim_generate_json(IN p_reportids json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	
	
--	IF EXISTS(SELECT 'X' FROM EmployeeSimReportGenerate WHERE ESR_UUID IN (SELECT ReportID 
--					FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS ReportIDFROM (SELECT JSONB_PATH_QUERY(P_ReportIDs::JSONB, "$[*]") json_data) t) jt1) LIMIT 1) THEN
--	BEGIN
--		START TRANSACTION;
--		SQL_SAFE_UPDATES := 0;
--		DELETE FROM EmployeeSimReportGenMapping WHERE ESR_UUID IN (SELECT ReportID 
--					FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS ReportIDFROM (SELECT JSONB_PATH_QUERY(P_ReportIDs::JSONB, "$[*]") json_data) t) jt1);
--		
--		DELETE FROM EmployeeSimReportGenerate WHERE ESR_UUID IN (SELECT ReportID 
--					FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS ReportIDFROM (SELECT JSONB_PATH_QUERY(P_ReportIDs::JSONB, "$[*]") json_data) t) jt1);
--		COMMIT;
--		
--		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
--	END;
--	ELSE 
--	BEGIN 
--		OPEN cur2 FOR SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
--	END;
--	END IF;

	IF EXISTS(SELECT 'X' FROM EmployeeSimReportGenerate 
			  WHERE ESR_UUID IN (SELECT jsonb_array_elements_text(P_ReportIDs::jsonb))) THEN
	
		DELETE FROM EmployeeSimReportGenMapping WHERE ESR_UUID IN (SELECT jsonb_array_elements_text(P_ReportIDs::jsonb));
		
		DELETE FROM EmployeeSimReportGenerate WHERE ESR_UUID IN (SELECT jsonb_array_elements_text(P_ReportIDs::jsonb));
		
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;

	ELSE
				

		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;

	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Reports_Employee_Sim_Generate_JSON', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_employee_sim_schedule(IN p_loginid character varying, IN p_orgid bigint, IN p_ess_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    
	DECLARE 
	V_OrgID		BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM EmployeeSimScheduleDetails WHERE ESS_UUID = P_ESS_UUID LIMIT 1) THEN
				BEGIN	
--                    START TRANSACTION;
--					SQL_SAFE_UPDATES := 0;
					DELETE  FROM EmployeeSimScheduleDetails WHERE ESS_UUID = P_ESS_UUID;
					DELETE  FROM EmployeeSimScheduleMapping WHERE ESS_UUID = P_ESS_UUID;
--					COMMIT;
                    
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_Employee_Sim_Schedule', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_employeeassets_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_reportid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID		BIGINT;
 	V_ExcelURL	VARCHAR(100);
 	V_PdfURL	VARCHAR(100);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM EmployeeAssetReport WHERE ReportID = P_ReportID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN
					SELECT ExcelURL, PdfURL INTO V_ExcelURL, V_PdfURL 
                    FROM EmployeeAssetReport
					WHERE ReportID = P_ReportID AND OrgID = P_OrgID;
                    
--                  START TRANSACTION;
--					SQL_SAFE_UPDATES := 0;                    
                    DELETE FROM EmployeeReportMapping WHERE ReportID = P_ReportID AND OrgID = P_OrgID;
					DELETE FROM EmployeeAssetReport WHERE ReportID = P_ReportID AND OrgID = P_OrgID;
--					COMMIT;
                    
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;

                    OPEN cur2 FOR SELECT V_ExcelURL AS excel, V_PdfURL AS pdf;

					END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 39;
				END;
				END IF;
			END;
			
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_EmployeeAssets_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_employeeassets_generate_json(IN p_reportids json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" TEXT;
BEGIN
	
	
--	IF EXISTS(SELECT 'X' FROM EmployeeAssetReport WHERE ReportID IN (SELECT ReportID 
--					FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS ReportIDFROM (SELECT JSONB_PATH_QUERY(P_ReportIDs::JSONB, "$[*]") json_data) t) jt1) LIMIT 1) THEN
--	BEGIN
--		START TRANSACTION;
--		SQL_SAFE_UPDATES := 0;
--		DELETE FROM EmployeeReportMapping WHERE ReportID IN (SELECT ReportID 
--					FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS ReportIDFROM (SELECT JSONB_PATH_QUERY(P_ReportIDs::JSONB, "$[*]") json_data) t) jt1);
--		
--		DELETE FROM EmployeeAssetReport WHERE ReportID IN (SELECT ReportID 
--					FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS ReportIDFROM (SELECT JSONB_PATH_QUERY(P_ReportIDs::JSONB, "$[*]") json_data) t) jt1);
--		COMMIT;
--		
--		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
--	END;
--	ELSE 
--	BEGIN 
--		OPEN cur2 FOR SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
--	END;
--	END IF;
	
	IF EXISTS(SELECT 'X' FROM EmployeeAssetReport WHERE ReportID IN (SELECT jsonb_array_elements_text(P_ReportIDs::jsonb))) THEN
		DELETE FROM EmployeeAssetReport WHERE ReportID IN (SELECT jsonb_array_elements_text(P_ReportIDs::jsonb));

		DELETE FROM EmployeeReportMapping WHERE ReportID IN (SELECT jsonb_array_elements_text(P_ReportIDs::jsonb));

		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
	ELSE
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;

	END IF;
		
	

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Reports_EmployeeAssets_Generate_JSON', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_employeeassets_schedule(IN p_loginid character varying, IN p_orgid bigint, IN p_eas_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    
	DECLARE 
	V_OrgID		BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM EmployeeAssetsScheduleDetails WHERE EAS_UUID = P_EAS_UUID LIMIT 1) THEN
				BEGIN	
--                  START TRANSACTION;
--					SQL_SAFE_UPDATES := 0;
					DELETE  FROM EmployeeAssetScheduleMapping WHERE EAS_UUID = P_EAS_UUID;
					DELETE  FROM EmployeeAssetsScheduleDetails WHERE EAS_UUID = P_EAS_UUID;
--					COMMIT;
                    
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_EmployeeAssets_Schedule', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_simemp_history_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_aehreport_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID		BIGINT;
 	V_ExcelURL	VARCHAR(100);
 	V_PdfURL	VARCHAR(100);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM AssetEmpHistoryReportGenerate WHERE AEHReport_UUID = P_AEHReport_UUID AND OrgId = P_OrgId AND AssetType = 'SIM' LIMIT 1) THEN
				BEGIN
					SELECT ExcelURL, PdfURL INTO V_ExcelURL, V_PdfURL 
                    FROM AssetEmpHistoryReportGenerate
					WHERE AssetType = 'SIM' AND AEHReport_UUID = P_AEHReport_UUID AND OrgID = P_OrgID;
                    
--					SQL_SAFE_UPDATES := 0;
					DELETE FROM AssetEmpHistoryReportGenerate
					WHERE AEHReport_UUID = P_AEHReport_UUID AND OrgID = P_OrgID;

					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;

                    OPEN cur2 FOR SELECT V_ExcelURL AS excel, V_PdfURL AS pdf;

					END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
				END;
				END IF;
			END;
			
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_Reports_SimEmp_History_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_reports_simemp_history_generate_json(IN p_aehreport_uuids json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	
	
--	IF EXISTS(SELECT 'X' FROM AssetEmpHistoryReportGenerate WHERE AEHReport_UUID IN (SELECT AEHReport_UUID 
--				FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS AEHReport_UUIDFROM (SELECT JSONB_PATH_QUERY(P_AEHReport_UUIDs::JSONB, "$[*]") json_data) t) jt1) LIMIT 1) THEN
--	BEGIN
--		SQL_SAFE_UPDATES := 0;
--		DELETE FROM AssetEmpHistoryReportGenerate
--		WHERE AssetType = 'SIM' AND AEHReport_UUID IN 
--        (SELECT AEHReport_UUID FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS AEHReport_UUIDFROM (SELECT JSONB_PATH_QUERY(P_AEHReport_UUIDs::JSONB, "$[*]") json_data) t) jt1);
--
--		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
--	END;
--	ELSE 
--	BEGIN
--		OPEN cur2 FOR SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
--	END;
--	END IF;

	IF EXISTS(SELECT 'X' FROM AssetEmpHistoryReportGenerate WHERE AEHReport_UUID IN (SELECT jsonb_array_elements_text(P_AEHReport_UUIDs::jsonb))) THEN
		
		DELETE FROM AssetEmpHistoryReportGenerate
		WHERE AssetType = 'SIM' AND AEHReport_UUID IN (SELECT jsonb_array_elements_text(P_AEHReport_UUIDs::jsonb));
		
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
	ELSE

		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;

	END IF;

	


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Delete_Reports_SimEmp_History_Generate_JSON', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_roles(IN p_role_id character varying, IN p_orgid bigint, IN p_loginuserid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
/*

call function:
begin;

call sp_Delete_Roles('003529CA3D2211F0AFA9000C2971ED6B',249,'2C6B6F819D9711EFAA0D000C2971ED6B','c1');
fetch all from c1;

commit;

SELECT * FROM ROLES WHERE roleid not in (SELECT RoleID FROM UserDetail  ) 

*/


DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
    
	
    
	IF NOT EXISTS(SELECT 'X' FROM UserDetail WHERE RoleID = P_Role_ID AND OrgID = P_OrgID LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM Roles WHERE RoleID = P_Role_ID AND OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			START TRANSACTION;
--				SQL_SAFE_UPDATES := 0;
				DELETE FROM RoleFeatureMap WHERE RoleID = P_Role_ID AND OrgID = P_OrgID;
				
				DELETE FROM Roles WHERE RoleID = P_Role_ID AND OrgID = P_OrgID;
			COMMIT;
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
		END;
		ELSE
		BEGIN
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 15;
		END;
		END IF;
	END;
	ELSE
	BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 14;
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
                VALUES ('Delete_Roles', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_simdetails(IN p_loginid character varying, IN p_orgid bigint, IN p_simid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
/*
BEGIN;
CALL sp_delete_simdetails('B22601CFB91911EFBDA1000C2971ED6B',51,'4FEB047B08C711F0969F000C2971ED6B','c1');


FETCH ALL FROM c1;

COMMIT;

ROLLBACK;

SELECT * FROM UserDetail;
SELECT * FROM SimDetails WHERE  OrgID = 51


*/

	DECLARE 
	V_OrgID		BIGINT;
    V_SD_ID		BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	
    
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS (SELECT 'X' FROM SimDetails WHERE SimID = P_SimID AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN  
--					SQL_SAFE_UPDATES := 0;                    
                    DELETE FROM SimDetails WHERE (SimID,OrgID) = (SELECT SimID,OrgID FROM SimDetails WHERE SimID = P_SimID AND OrgID = P_OrgID LIMIT 1)  ;
					
                    SELECT SD_ID INTO V_SD_ID FROM SimDetails WHERE SimID = P_SimID AND OrgID = P_OrgID LIMIT 1;

					SELECT s.sts, s.msg INTO sts, msg, V_SD_ID AS sim_autoincr FROM StatusMessage as s WHERE sm_id = 3;					
				END;
				ELSE
                BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 57;					
                END;
				END IF;
            END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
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
                VALUES ('Delete_SimDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_delete_userdetail(IN p_loginuserid character varying, IN p_userid character varying, IN p_orgid bigint, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
/*
begin;
call sp_delete_userdetail('2C6B6F819D9711EFAA0D000C2971ED6B','5E8F3B00E53D11EFBA7E000C2971ED6B',51,'c1');

fetch all from c1;
commit;

SELECT * FROM UserDetail where orgid  in (SELECT orgid FROM OrgDetail);

SELECT orgid FROM OrgDetail

*/
DECLARE
v_handler_invoked TEXT;
"ErrMsg" text;
BEGIN
	
	
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginUserID AND UserType = 1 LIMIT 1) THEN
    BEGIN
		  IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID  LIMIT 1) THEN
		  BEGIN
				IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_UserID AND  OrgID = P_OrgID  LIMIT 1) THEN
				BEGIN
--					SQL_SAFE_UPDATES := 0;
					DELETE FROM UserDetail WHERE UserID = P_UserID;
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 3;
                END;
                ELSE 
                BEGIN 
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 23;
                END;
                END IF;

          END;
          ELSE 
          BEGIN 
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;
          END;
          END IF;
	END;
    ELSE
    BEGIN
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 5;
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
                VALUES ('Delete_UserDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;