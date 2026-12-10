
get_working_dir(){
  WORK_DIR=".tmp"

  rm -rf "$WORK_DIR"
  
  echo "$WORK_DIR"
}