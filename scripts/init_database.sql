select current_database();
/*
	Script Purpose :
		This script sets up three schemas within the database: 'bronze', 'silver' and 'gold'.  
*/

--Creating the architecture layers

--Bronze layer
create schema bronze;

--Silver Layer
create schema silver;

--Gold Layer
create schema gold;
