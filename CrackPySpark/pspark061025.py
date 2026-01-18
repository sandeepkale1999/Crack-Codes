# get null count of each column in pyspark 
from pyspark.sql import SparkSession
from pyspark.sql.functions import col, sum as _sum

# Create Spark session
spark = SparkSession.builder.appName("NullCheck").getOrCreate()

# Sample DataFrame
data = [
    (1, "John", None),
    (2, None, 5000),
    (3, "Alice", 6000),
    (4, "Bob", None)
]
columns = ["emp_id", "name", "salary"]

df = spark.createDataFrame(data, columns)


# get null count of each column in pyspark 
null_count = df.select([_sum(col(c).isNull().cast('int')).alias(c) for c in df.columns])

+------+----+------+
|emp_id|name|salary|
+------+----+------+
|     0|   1|     2|
+------+----+------+

#============================================================================================