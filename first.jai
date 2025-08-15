#import "Basic";
#run test_DAG_code();
test_DAG_code :: () {

    Entity :: struct {
        kind: enum_flags {ARROW ;CHARACTER;LIGHT;DOOR;BULLET;ROCK;};
        data: [64]u8;
    };

    entities: [6]Entity;
    update_entities :: (entities: []Entity) {
        for e: entities {
            if e.kind == {
                case .CHARACTER;
                case .DOOR;
                case .ARROW;
                case .BULLET;
                case .ROCK; /* maybe dont prepare rock for projectile behavior because it's too slow */
                case;
            }

            kind_flag := 1 << e.kind;
            // using,only(kind) type_of(Entity.kind); //1 25 46
            f: type_of(Entity.kind);
            if kind_flag & (1 <<f.ARROW | 1<<f.BULLET | 1<<f.ROCK) {log("1: first combo");/* do projectile job */ }
            if kind_flag & (1 <<f.CHARACTER | 1<<f.DOOR) {log("1: second combo");/* do skeletal animation job */ }
            if kind_flag & (1 <<f.CHARACTER) {log("1: % % % %",kind_flag,1 <<f.CHARACTER,1<<f.DOOR, kind_flag & (1 << f.CHARACTER | 1 << f.DOOR));/* do character job */ }
            if kind_flag & (1 <<f.ARROW) {log("1: im an arrow");/* do maybe set on fire job */ }

        }

    }


    update_entities2 :: (entities: []Entity) {
        JOB_FLAGS :: enum_flags {PROJECTILE; SKELETAL_ANIM; MOVED_BY_INPUT; IS_ON_FIRE;};
        for e: entities {
            job_flags: JOB_FLAGS;
            if e.kind == {
                case .CHARACTER; job_flags |= .SKELETAL_ANIM | .MOVED_BY_INPUT;
                case .DOOR; job_flags |= .SKELETAL_ANIM | .IS_ON_FIRE; //logic to set these flags here, ei wooden door near fire.
                case .ARROW; job_flags |= .PROJECTILE | .IS_ON_FIRE;
                case .BULLET; job_flags |= .PROJECTILE;
                case .ROCK;
                            /* maybe dont prepare rock for projectile behavior because it's too slow */
                            //if rockdata.is_fast_enough then
                            job_flags |= .PROJECTILE;
                case;
            }

            if job_flags & JOB_FLAGS.PROJECTILE {log("2: first entry");/* do projectile job */ }
            if job_flags & JOB_FLAGS.SKELETAL_ANIM {log("2: second job");/* do skeletal animation job */ }
            if job_flags & JOB_FLAGS.MOVED_BY_INPUT {log("2: moved by input");/* do moving job */ }
            if job_flags & JOB_FLAGS.IS_ON_FIRE {log("2: im an arrow");/* do maybe set on fire job */ }

        }

    }



    update_entities3 :: (entities: []Entity)  {
        JOB_FLAGS :: enum_flags {PROJECTILE; SKELETAL_ANIM; MOVED_BY_INPUT; IS_ON_FIRE;};
        for e: entities {
            job_flags: JOB_FLAGS;
            if e.kind == {
                case .CHARACTER; job_flags |= .SKELETAL_ANIM | .MOVED_BY_INPUT;
                case .DOOR; job_flags |= .SKELETAL_ANIM | .IS_ON_FIRE; //logic to set these flags here, ei wooden door near fire.
                case .ARROW; job_flags |= .PROJECTILE | .IS_ON_FIRE;
                case .BULLET; job_flags |= .PROJECTILE;
                case .ROCK;
                            /* maybe dont prepare rock for projectile behavior because it's too slow */
                            //if rockdata.is_fast_enough then
                            job_flags |= .PROJECTILE;
                case;
            }

            if job_flags & JOB_FLAGS.PROJECTILE {log("3: projectile ");/* do projectile job */ }
            if job_flags & JOB_FLAGS.SKELETAL_ANIM {log("3: skeletal ");/* do skeletal animation job */ }
            if job_flags & JOB_FLAGS.MOVED_BY_INPUT {
            log("3: moved by input ");/* do moving job */
                // if e.data[24] == 0 then job_flags |= .IS_ON_FIRE; //player can be set on fire too, maybe affectd by projectile job ?
                //better code but only works on cpp: kinda nonsese I think, unless we have a lot of these in this section of the DAP
                job_flags |= (e.data[24] == 0).(JOB_FLAGS) * JOB_FLAGS.IS_ON_FIRE;
            }
            if job_flags & JOB_FLAGS.IS_ON_FIRE {log("3: im on fire! ");/* do maybe set on fire job */ }

        }

    }



    update_entities4 :: (entities: []Entity)  {
        JOB_FLAGS :: enum_flags {PROJECTILE; SKELETAL_ANIM; MOVED_BY_INPUT; IS_ON_FIRE;};
        SKELETAL_KINDS :: enum_flags {ANIM_BEGIN; ANIM_END;};
        JOB_DATAS :: struct {
            flags: JOB_FLAGS;
            projectile: struct {dmg: int; fire: bool;};
            skeletal_anim: struct {current_anim: int; anim_time: float32;};
            skeletal_kind: SKELETAL_KINDS;
         };
        for e: entities {
            job: JOB_DATAS;
            if e.kind == {
                case .CHARACTER; job.flags |= .SKELETAL_ANIM | .MOVED_BY_INPUT;
                            job.skeletal_anim.current_anim = 1; //walk
                            job.skeletal_anim.anim_time += 1/60;
                            job.skeletal_kind = .ANIM_END;
                case .DOOR; job.flags |= .SKELETAL_ANIM | .IS_ON_FIRE; //logic to set these flags here, ei wooden door near fire.
                            job.skeletal_anim.current_anim = 6; //start opening
                            job.skeletal_anim.anim_time += 1/60;
                            job.skeletal_kind = .ANIM_BEGIN;
                case .ARROW; job.flags |= .PROJECTILE | .IS_ON_FIRE;
                            job.projectile.dmg = 20;
                            job.projectile.fire = true;
                case .BULLET; job.flags |= .PROJECTILE;
                            job.projectile.dmg = 50;
                case .ROCK;
                            /* maybe dont prepare rock for projectile behavior because it's too slow */
                            //if rockdata.is_fast_enough then
                            job.flags |= .PROJECTILE;
                            job.projectile.dmg = 5;
                case;
            }

            //this is becoming crazier over time
            if job.flags & JOB_FLAGS.PROJECTILE {
            log("3: projectile ");/* do projectile job */

            }
            if job.flags & JOB_FLAGS.SKELETAL_ANIM {
            log("3: skeletal ");/* do skeletal animation job */
                if job.skeletal_kind == {
                    case .ANIM_BEGIN;
                    case .ANIM_END;
                }
            }
            if job.flags & JOB_FLAGS.MOVED_BY_INPUT {
            log("3: moved by input ");/* do moving job */
                // if e.data[24] == 0 then job.flags |= .IS_ON_FIRE; //player can be set on fire too, maybe affectd by projectile job ?
                //better code but only works on cpp: kinda nonsese I think, unless we have a lot of these in this section of the DAP
                job.flags |= (e.data[24] == 0).(JOB_FLAGS) * JOB_FLAGS.IS_ON_FIRE;
            }
            if job.flags & JOB_FLAGS.IS_ON_FIRE {log("3: im on fire! ");/* do maybe set on fire job */ }

        }

    }

    for *entities it.kind |= .CHARACTER | .DOOR; //this is for update case 1
    update_entities(entities);

    for *entities it.kind = .CHARACTER; //this is for update case 2
    update_entities2(entities);


    for *entities it.kind = .CHARACTER; //this is for update case 3
    update_entities3(entities);


    for *entities it.kind = .CHARACTER; //this is for update case 4
    update_entities4(entities);
}