let () = print_string (Lwt_main.run (Check.run ~now:Unix.gettimeofday ~base_url:Sys.argv.(1)))
